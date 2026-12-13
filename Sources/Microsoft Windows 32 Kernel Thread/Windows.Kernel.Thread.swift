#if Kernel && os(Windows)
    public import Memory
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel {

        public enum Thread: Sendable {}
    }

    extension Microsoft.Windows.`32`.Kernel.Thread {

        @inlinable
        public static func create(
            stack size: Memory.Address.Count? = nil,
            _ body: @escaping @Sendable () -> Void
        ) throws(Microsoft.Windows.`32`.Kernel.Thread.Error) -> Microsoft.Windows.`32`.Kernel.Thread.Handle {
            let reserved = size.map { UInt($0) } ?? 0

            let context = UnsafeMutablePointer<(@Sendable () -> Void)>.allocate(capacity: 1)
            unsafe context.initialize(to: body)

            let threadProc: LPTHREAD_START_ROUTINE = { ctx in
                guard let ctx = unsafe ctx else { return 0 }
                let bodyPtr = unsafe ctx.assumingMemoryBound(to: (@Sendable () -> Void).self)
                let work = unsafe bodyPtr.move()
                unsafe bodyPtr.deallocate()
                work()
                return 0
            }

            let handle = unsafe CreateThread(
                nil,
                SIZE_T(reserved),
                threadProc,
                context,
                reserved == 0 ? 0 : DWORD(STACK_SIZE_PARAM_IS_A_RESERVATION),
                nil
            )

            guard let handle = unsafe handle else {

                let lastError = Error::Error.captureLastError()
                unsafe context.deinitialize(count: 1)
                unsafe context.deallocate()
                throw .create(Error::Error(code: lastError))
            }

            return unsafe Microsoft.Windows.`32`.Kernel.Thread.Handle(_handle: handle)
        }

        @inlinable
        public static func join(
            _ handle: Microsoft.Windows.`32`.Kernel.Thread.Handle,
            timeout: UInt32 = INFINITE
        ) -> Bool {
            let result = unsafe WaitForSingleObject(handle._handle, timeout)
            return result == WAIT_OBJECT_0
        }

        @inlinable
        public static func close(_ handle: Microsoft.Windows.`32`.Kernel.Thread.Handle) {
            _ = unsafe CloseHandle(handle._handle)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread {

        @inlinable
        public static func yield() {
            _ = SwitchToThread()
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread {

        @inlinable
        public static func current() -> Microsoft.Windows.`32`.Kernel.Thread.Handle {
            unsafe Microsoft.Windows.`32`.Kernel.Thread.Handle(_handle: GetCurrentThread())
        }

        @available(
            *,
            deprecated,
            message: "Use Microsoft.Windows.`32`.Kernel.Thread.ID.current for portable, typed thread identity."
        )
        @inlinable
        public static func currentID() -> DWORD {
            GetCurrentThreadId()
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Handle {

        @inlinable
        package init(_handle: HANDLE) {
            self = Self(rawValue: UInt(bitPattern: _handle))
        }

        @inlinable
        package var _handle: HANDLE {
            guard let handle = unsafe HANDLE(bitPattern: Int(rawValue)) else {
                preconditionFailure("Thread handle raw value 0 is not a valid HANDLE")
            }
            return unsafe handle
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Handle {

        public var isCurrent: Bool {
            unsafe GetThreadId(_handle) == GetCurrentThreadId()
        }

        public consuming func join() throws(Microsoft.Windows.`32`.Kernel.Thread.Error) {
            defer { _ = unsafe CloseHandle(_handle) }
            guard unsafe WaitForSingleObject(_handle, INFINITE) == WAIT_OBJECT_0 else {
                throw .join(Error::Error(code: .win32(GetLastError())))
            }
        }

        public consuming func detach() {
            _ = unsafe CloseHandle(_handle)
        }
    }

#endif
