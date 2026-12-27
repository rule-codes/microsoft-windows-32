#if File && os(Windows)
    internal import Synchronization
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Process {

        public static func exited(
            _ process: borrowing Microsoft.Windows32.Kernel.Descriptor
        ) async throws(Microsoft.Windows32.Kernel.Process.Error) -> Bool {
            guard process.isValid, let handle = unsafe HANDLE(bitPattern: process._rawValue) else {
                throw .wait(.win32(UInt32(ERROR_INVALID_HANDLE)))
            }
            let wait = ExitWait()
            let answer: Result<Bool, Microsoft.Windows32.Kernel.Process.Error> = await withTaskCancellationHandler {
                await withCheckedContinuation { continuation in
                    unsafe wait.start(handle, continuation)
                }
            } onCancel: {
                wait.cancel()
            }
            return try answer.get()
        }
    }

    // SAFETY: the state is behind a lock; the pool's callback and the task's cancellation run on other threads and
    // must not wait for an actor.
    private final class ExitWait: Sendable {

        // SAFETY: a lock, because the pool's callback is not on any actor and must take the continuation at once.
        private let state = Mutex(State())
    }

    extension ExitWait {
        private struct State {
            var continuation: CheckedContinuation<Result<Bool, Microsoft.Windows32.Kernel.Process.Error>, Never>?
            var registration: UInt = 0
            var cancelled = false
        }

        @unsafe
        func start(
            _ process: HANDLE,
            _ continuation: CheckedContinuation<Result<Bool, Microsoft.Windows32.Kernel.Process.Error>, Never>
        ) {
            let context = unsafe Unmanaged.passRetained(self)
            let refused: Result<Bool, Microsoft.Windows32.Kernel.Process.Error>? = state.withLock { state in
                if state.cancelled { return .success(false) }
                var registration: HANDLE? = nil
                let registered = unsafe RegisterWaitForSingleObject(
                    &registration,
                    process,
                    { context, _ in
                        guard let context = unsafe context else { return }
                        unsafe Unmanaged<ExitWait>.fromOpaque(context).takeUnretainedValue().signalled()
                    },
                    context.toOpaque(),
                    INFINITE,
                    ULONG(WT_EXECUTEONLYONCE)
                )
                guard registered else {
                    return .failure(.wait(.win32(GetLastError())))
                }
                state.registration = UInt(bitPattern: registration)
                state.continuation = continuation
                return nil
            }
            if let refused {
                unsafe context.release()
                continuation.resume(returning: refused)
            }
        }

        private func signalled() {
            let ended = state.withLock { state in
                let continuation = state.continuation
                state.continuation = nil
                let registration = state.registration
                if continuation != nil { state.registration = 0 }
                return (continuation, registration)
            }
            guard let continuation = ended.0 else { return }
            _ = unsafe UnregisterWaitEx(HANDLE(bitPattern: ended.1), nil)
            unsafe Unmanaged.passUnretained(self).release()
            continuation.resume(returning: .success(true))
        }

        func cancel() {
            let ended = state.withLock { state in
                state.cancelled = true
                let continuation = state.continuation
                state.continuation = nil
                let registration = state.registration
                if continuation != nil { state.registration = 0 }
                return (continuation, registration)
            }
            guard let continuation = ended.0 else { return }
            _ = unsafe UnregisterWaitEx(HANDLE(bitPattern: ended.1), INVALID_HANDLE_VALUE)
            unsafe Unmanaged.passUnretained(self).release()
            continuation.resume(returning: .success(false))
        }
    }
#endif
