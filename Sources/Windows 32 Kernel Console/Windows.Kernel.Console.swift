#if os(Windows)
    public import WinSDK

    extension Windows.`32`.Kernel {

        public enum Console {}
    }

    extension Windows.`32`.Kernel.Console {

        @inlinable
        package static func standardInput() -> HANDLE? {
            let handle = GetStdHandle(DWORD(STD_INPUT_HANDLE))
            return handle == INVALID_HANDLE_VALUE ? nil : handle
        }

        @inlinable
        package static func standardOutput() -> HANDLE? {
            let handle = GetStdHandle(DWORD(STD_OUTPUT_HANDLE))
            return handle == INVALID_HANDLE_VALUE ? nil : handle
        }

        @inlinable
        package static func standardError() -> HANDLE? {
            let handle = GetStdHandle(DWORD(STD_ERROR_HANDLE))
            return handle == INVALID_HANDLE_VALUE ? nil : handle
        }

        @inlinable
        package static func isConsole(_ handle: HANDLE) -> Bool {
            var mode: DWORD = 0
            return GetConsoleMode(handle, &mode)
        }
    }

    extension Windows.`32`.Kernel.Console {

        @inlinable
        package static func getInputMode(_ handle: HANDLE) -> InputMode? {
            var mode: DWORD = 0
            guard GetConsoleMode(handle, &mode) else { return nil }
            return InputMode(rawValue: UInt32(mode))
        }

        @inlinable
        @discardableResult
        package static func setInputMode(_ handle: HANDLE, mode: InputMode) -> Bool {
            // swift-linter:disable:next raw value access
            // REASON: the console mode's C bits, handed to SetConsoleMode, the Win32 call this literal layer mirrors.
            SetConsoleMode(handle, DWORD(mode.rawValue))
        }

        @inlinable
        package static func getOutputMode(_ handle: HANDLE) -> OutputMode? {
            var mode: DWORD = 0
            guard GetConsoleMode(handle, &mode) else { return nil }
            return OutputMode(rawValue: UInt32(mode))
        }

        @inlinable
        @discardableResult
        package static func setOutputMode(_ handle: HANDLE, mode: OutputMode) -> Bool {
            // swift-linter:disable:next raw value access
            // REASON: the console mode's C bits, handed to SetConsoleMode, the Win32 call this literal layer mirrors.
            SetConsoleMode(handle, DWORD(mode.rawValue))
        }
    }

    extension Windows.`32`.Kernel.Console {

        @inlinable
        public static func read(
            _ handle: HANDLE,
            into buffer: UnsafeMutableBufferPointer<WCHAR>
        ) -> Int? {
            var charsRead: DWORD = 0
            guard ReadConsoleW(handle, buffer.baseAddress, DWORD(buffer.count), &charsRead, nil)
            else {
                return nil
            }
            return Int(charsRead)
        }

        @inlinable
        public static func write(
            _ handle: HANDLE,
            from buffer: UnsafeBufferPointer<WCHAR>
        ) -> Int? {
            var charsWritten: DWORD = 0
            guard WriteConsoleW(handle, buffer.baseAddress, DWORD(buffer.count), &charsWritten, nil)
            else {
                return nil
            }
            return Int(charsWritten)
        }

        @inlinable
        package static func write(_ handle: HANDLE, string: String) -> Int? {
            var utf16 = Array(string.utf16)
            return utf16.withUnsafeBufferPointer { buffer in
                let wcharBuffer = UnsafeBufferPointer<WCHAR>(
                    start: UnsafeRawPointer(buffer.baseAddress)?.assumingMemoryBound(
                        to: WCHAR.self
                    ),
                    count: buffer.count
                )
                return write(handle, from: wcharBuffer)
            }
        }
    }

    extension Windows.`32`.Kernel.Console {

        package static func getScreenBufferInfo(_ handle: HANDLE) -> ScreenBufferInfo? {
            var info = CONSOLE_SCREEN_BUFFER_INFO()
            guard GetConsoleScreenBufferInfo(handle, &info) else { return nil }
            return ScreenBufferInfo(info)
        }

        @inlinable
        @discardableResult
        package static func setCursorPosition(_ handle: HANDLE, x: Int, y: Int) -> Bool {
            let coord = COORD(X: SHORT(x), Y: SHORT(y))
            return SetConsoleCursorPosition(handle, coord)
        }
    }

#endif
