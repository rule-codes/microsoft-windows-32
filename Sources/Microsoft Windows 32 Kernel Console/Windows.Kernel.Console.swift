#if Kernel && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel {

        @frozen public enum Console {}
    }

    extension Microsoft.Windows.`32`.Kernel.Console {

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
        package static func isConsole(_ handle: HANDLE) -> Bool {
            var mode: DWORD = 0
            return unsafe GetConsoleMode(handle, &mode)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console {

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
        package static func getOutputMode(_ handle: HANDLE) -> OutputMode? {
            var mode: DWORD = 0
            guard unsafe GetConsoleMode(handle, &mode) else { return nil }
            return OutputMode(rawValue: UInt32(mode))
        }

        @inlinable
        @discardableResult
        package static func setOutputMode(_ handle: HANDLE, mode: OutputMode) -> Bool {
            unsafe WinSDK.SetConsoleMode(handle, DWORD(mode.rawValue))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console {

        @inlinable
        package static func read(
            _ handle: HANDLE,
            into buffer: UnsafeMutableBufferPointer<UInt16>
        ) -> Int? {
            var charsRead: DWORD = 0
            guard unsafe ReadConsoleW(handle, buffer.baseAddress, DWORD(buffer.count), &charsRead, nil)
            else {
                return nil
            }
            return Int(charsRead)
        }

        @inlinable
        package static func write(
            _ handle: HANDLE,
            from buffer: UnsafeBufferPointer<UInt16>
        ) -> Int? {
            var charsWritten: DWORD = 0
            guard unsafe WriteConsoleW(handle, buffer.baseAddress, DWORD(buffer.count), &charsWritten, nil)
            else {
                return nil
            }
            return Int(charsWritten)
        }

        @inlinable
        package static func write(_ handle: HANDLE, string: String) -> Int? {
            let utf16 = Array(string.utf16)
            return utf16.withUnsafeBufferPointer { buffer in
                let wcharBuffer = unsafe UnsafeBufferPointer<WCHAR>(
                    start: UnsafeRawPointer(buffer.baseAddress)?.assumingMemoryBound(
                        to: WCHAR.self
                    ),
                    count: buffer.count
                )
                return unsafe write(handle, from: wcharBuffer)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console {

        package static func getScreenBufferInfo(_ handle: HANDLE) -> ScreenBufferInfo? {
            var info = CONSOLE_SCREEN_BUFFER_INFO()
            guard unsafe GetConsoleScreenBufferInfo(handle, &info) else { return nil }
            return ScreenBufferInfo(info)
        }

        @inlinable
        @discardableResult
        package static func setCursorPosition(_ handle: HANDLE, x: Int, y: Int) -> Bool {
            let coord = COORD(X: SHORT(x), Y: SHORT(y))
            return unsafe SetConsoleCursorPosition(handle, coord)
        }
    }

#endif
