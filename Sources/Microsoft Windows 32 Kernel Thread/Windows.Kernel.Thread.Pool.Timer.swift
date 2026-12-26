#if Kernel && os(Windows)
    internal import Error
    internal import WinSDK
    internal import Synchronization

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        public struct Timer: ~Copyable, Sendable {
            private let word: UInt
            private let state: State
            private let cleanup: Cleanup?

            public init(
                on pool: borrowing Microsoft.Windows32.Kernel.Thread.Pool,
                in environment: Environment = .init(),
                _ body: @escaping @Sendable (borrowing Firing) -> Void
            ) throws(Microsoft.Windows32.Kernel.Thread.Pool.Error) {
                let state = State(runsLong: environment.runsLong, body)
                let context = unsafe UInt(bitPattern: Unmanaged.passUnretained(state).toOpaque())
                let target = pool.word
                var code: DWORD = 0
                let create: () -> UInt = {
                    unsafe environment.withRaw(pool: target) { raw in
                        let timer = unsafe CreateThreadpoolTimer(
                            { instance, context, timer in
                                guard let context = unsafe context else { return }
                                let state = unsafe Unmanaged<State>.fromOpaque(context).takeUnretainedValue()
                                state.body(
                                    Firing(
                                        callback: Microsoft.Windows32.Kernel.Thread.Pool.Callback(
                                            instance: UInt(bitPattern: instance),
                                            runsLong: state.runsLong
                                        ),
                                        word: UInt(bitPattern: timer),
                                        state: state
                                    )
                                )
                            },
                            UnsafeMutableRawPointer(bitPattern: context),
                            raw
                        )
                        if unsafe timer == nil { code = GetLastError() }
                        return UInt(bitPattern: timer)
                    }
                }
                let word: UInt? =
                    if let cleanup = environment.cleanup {
                        cleanup.use(create)
                    } else {
                        create()
                    }
                guard let word else { throw .closed }
                guard word != 0 else { throw .create(Error::Error(code: .win32(code))) }
                self.word = word
                self.state = state
                self.cleanup = environment.cleanup
            }

            deinit {
                let word = self.word
                let state = self.state
                let close: () -> Void = {
                    state.stopping.store(true, ordering: .sequentiallyConsistent)
                    for _ in 0..<2 {
                        Firing.stop(word: word)
                        unsafe WaitForThreadpoolTimerCallbacks(OpaquePointer(bitPattern: word), true)
                    }
                    unsafe CloseThreadpoolTimer(OpaquePointer(bitPattern: word))
                }
                if let cleanup {
                    _ = cleanup.use(close)
                } else {
                    close()
                }
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool.Timer {

        public func schedule(
            after delay: Swift.Duration,
            tolerance: Swift.Duration = .zero,
            period: Swift.Duration? = nil
        ) {
            used { Firing.set(word: word, after: delay, tolerance: tolerance, period: period) }
        }

        public func stop() {
            used { Firing.stop(word: word) }
        }

        public func wait() {
            used { unsafe WaitForThreadpoolTimerCallbacks(OpaquePointer(bitPattern: word), false) }
        }

        public func cancel() {
            used {
                Firing.stop(word: word)
                unsafe WaitForThreadpoolTimerCallbacks(OpaquePointer(bitPattern: word), true)
            }
        }

        private func used(_ body: () -> Void) {
            guard let cleanup else { return body() }
            _ = cleanup.use(body)
        }
    }

#endif
