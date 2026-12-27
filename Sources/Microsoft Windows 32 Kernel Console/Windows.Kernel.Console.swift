#if Kernel && os(Windows)
    public import WinSDK

    extension Microsoft.Windows32.Kernel {

        public enum Console {}
    }

    extension Microsoft.Windows32.Kernel.Console {

        @inlinable
        package static func standardInput() -> HANDLE? {
            let handle = unsafe GetStdHandle(DWORD(STD_INPUT_HANDLE))
            return unsafe handle == INVALID_HANDLE_VALUE ? nil : handle
        }

        @inlinable
        package static func standardOutput() -> HANDLE? {
            let handle = unsafe GetStdHandle(DWORD(STD_OUTPUT_HANDLE))
            return unsafe handle == INVALID_HANDLE_VALUE ? nil : handle
        }

        @inlinable
        package static func standardError() -> HANDLE? {
            let handle = unsafe GetStdHandle(DWORD(STD_ERROR_HANDLE))
            return unsafe handle == INVALID_HANDLE_VALUE ? nil : handle
        }

        @inlinable
        package static func isConsole(_ handle: HANDLE?) -> Bool {
            var mode: DWORD = 0
            return unsafe GetConsoleMode(handle, &mode)
        }
    }

    extension Microsoft.Windows32.Kernel.Console {

        @inlinable
        package static func getInputMode(_ handle: HANDLE) -> InputMode? {
            var mode: DWORD = 0
            guard unsafe GetConsoleMode(handle, &mode) else { return nil }
            return InputMode(rawValue: UInt32(mode))
        }

        @inlinable
        @discardableResult
        package static func setInputMode(_ handle: HANDLE, mode: InputMode) -> Bool {
            unsafe WinSDK.SetConsoleMode(handle, DWORD(mode.rawValue))
        }

        @inlinable
        package static func getOutputMode(_ handle: HANDLE?) -> OutputMode? {
            var mode: DWORD = 0
            guard unsafe GetConsoleMode(handle, &mode) else { return nil }
            return OutputMode(rawValue: UInt32(mode))
        }

        @inlinable
        @discardableResult
        package static func setOutputMode(_ handle: HANDLE?, mode: OutputMode) -> Bool {
            unsafe WinSDK.SetConsoleMode(handle, DWORD(mode.rawValue))
        }
    }

    extension Microsoft.Windows32.Kernel.Console {

        package static func getScreenBufferInfo(_ handle: HANDLE?) -> ScreenBufferInfo? {
            var info = CONSOLE_SCREEN_BUFFER_INFO()
            guard unsafe GetConsoleScreenBufferInfo(handle, &info) else { return nil }
            return ScreenBufferInfo(info)
        }
    }

#endif
