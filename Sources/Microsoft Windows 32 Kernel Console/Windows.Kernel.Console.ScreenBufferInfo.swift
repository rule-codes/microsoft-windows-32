#if Kernel && os(Windows)
    package import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Console {

        public struct ScreenBufferInfo {

            public let size: (width: Int, height: Int)

            public let cursorPosition: (x: Int, y: Int)

            package let attributes: WORD

            public let window: (left: Int, top: Int, right: Int, bottom: Int)

            public let maxWindowSize: (width: Int, height: Int)

            init(_ info: CONSOLE_SCREEN_BUFFER_INFO) {
                self.size = (Int(info.dwSize.X), Int(info.dwSize.Y))
                self.cursorPosition = (Int(info.dwCursorPosition.X), Int(info.dwCursorPosition.Y))
                self.attributes = info.wAttributes
                self.window = (
                    Int(info.srWindow.Left),
                    Int(info.srWindow.Top),
                    Int(info.srWindow.Right),
                    Int(info.srWindow.Bottom)
                )
                self.maxWindowSize = (
                    Int(info.dwMaximumWindowSize.X), Int(info.dwMaximumWindowSize.Y)
                )
            }
        }
    }

#endif
