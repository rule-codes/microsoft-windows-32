#if Message && os(Windows)
    public import Error
    public import WinSDK
    public import Microsoft_Windows_32
    public import Microsoft_Windows_32_Kernel
    public import Microsoft_Windows_32_Kernel_Thread

    extension Microsoft.Windows32.Message {

        public enum Queue {}
    }

    extension Microsoft.Windows32.Message.Queue {

        @inlinable
        public static func get(
            window: UInt = 0
        ) throws(Microsoft.Windows32.Message.Error) -> Microsoft.Windows32.Message {
            var message = unsafe MSG()
            let unwritten = UInt32.max
            unsafe message.message = unwritten
            _ = unsafe GetMessageW(&message, HWND(bitPattern: window), 0, 0)
            guard unsafe message.message != unwritten else {
                throw .get(.win32(GetLastError()))
            }
            return unsafe Microsoft.Windows32.Message(message)
        }

        @inlinable
        public static func take(window: UInt = 0) -> Microsoft.Windows32.Message? {
            peek(window: window, flags: UInt32(PM_REMOVE))
        }

        @inlinable
        public static func peek(window: UInt = 0) -> Microsoft.Windows32.Message? {
            peek(window: window, flags: UInt32(PM_NOREMOVE))
        }

        @usableFromInline
        package static func peek(window: UInt, flags: UInt32) -> Microsoft.Windows32.Message? {
            var message = unsafe MSG()
            guard unsafe PeekMessageW(&message, HWND(bitPattern: window), 0, 0, flags) else {
                return nil
            }
            return unsafe Microsoft.Windows32.Message(message)
        }

        @inlinable
        public static func post(
            _ kind: Microsoft.Windows32.Message.Kind,
            word: UInt = 0,
            long: UInt = 0,
            to thread: Microsoft.Windows32.Kernel.Thread.ID = .current
        ) throws(Microsoft.Windows32.Message.Error) {
            guard PostThreadMessageW(DWORD(UInt32(thread)), UInt32(kind), WPARAM(word), LPARAM(Int(bitPattern: long))) else {
                throw .post(.win32(GetLastError()))
            }
        }

        @inlinable
        public static func quit(code: Int32 = 0) {
            PostQuitMessage(code)
        }

        @inlinable
        public static func wait(
            timeout: Swift.Duration? = nil,
            wake: Microsoft.Windows32.Message.Wait.Wake = .all,
            options: Microsoft.Windows32.Message.Wait.Options = .input
        ) throws(Microsoft.Windows32.Message.Error) -> Microsoft.Windows32.Message.Wait.Result {
            try outcome(
                MsgWaitForMultipleObjectsEx(0, nil, milliseconds(timeout), UInt32(wake), UInt32(options)),
                count: 0
            )
        }

        @inlinable
        public static func wait(
            on wakeup: borrowing Microsoft.Windows32.Kernel.Descriptor,
            timeout: Swift.Duration? = nil,
            wake: Microsoft.Windows32.Message.Wait.Wake = .all,
            options: Microsoft.Windows32.Message.Wait.Options = .input
        ) throws(Microsoft.Windows32.Message.Error) -> Microsoft.Windows32.Message.Wait.Result {
            var handle = unsafe HANDLE(bitPattern: wakeup._rawValue)
            let result = unsafe MsgWaitForMultipleObjectsEx(
                1,
                &handle,
                milliseconds(timeout),
                UInt32(wake),
                UInt32(options)
            )
            return try outcome(result, count: 1)
        }

        public static func wait(
            on event: borrowing Microsoft.Windows32.Kernel.Event,
            timeout: Swift.Duration? = nil,
            wake: Microsoft.Windows32.Message.Wait.Wake = .all,
            options: Microsoft.Windows32.Message.Wait.Options = .input
        ) throws(Microsoft.Windows32.Message.Error) -> Microsoft.Windows32.Message.Wait.Result {
            try wait(on: event.descriptor, timeout: timeout, wake: wake, options: options)
        }

        @usableFromInline
        package static func milliseconds(_ timeout: Swift.Duration?) -> DWORD {
            guard let timeout else { return INFINITE }
            let (seconds, attoseconds) = timeout.components
            guard seconds >= 0 else { return 0 }
            let total = seconds.multipliedReportingOverflow(by: 1000)
            guard !total.overflow else { return INFINITE - 1 }
            let milliseconds = total.partialValue + attoseconds / 1_000_000_000_000_000
            return DWORD(min(milliseconds, Int64(INFINITE - 1)))
        }

        @usableFromInline
        package static func outcome(
            _ result: DWORD,
            count: DWORD
        ) throws(Microsoft.Windows32.Message.Error) -> Microsoft.Windows32.Message.Wait.Result {
            let abandoned: DWORD = 0x0000_0080
            let completion: DWORD = 0x0000_00C0
            switch result {
            case DWORD(WAIT_OBJECT_0) + count:
                return .message

            case DWORD(WAIT_OBJECT_0)..<(DWORD(WAIT_OBJECT_0) + count):
                return .signaled

            case abandoned..<(abandoned + count):
                return .abandoned

            case completion:
                return .completion

            case DWORD(WAIT_TIMEOUT):
                return .timeout

            default:
                throw .wait(.win32(GetLastError()))
            }
        }
    }

#endif
