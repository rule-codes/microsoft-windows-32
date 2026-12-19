#if Message && os(Windows)
    public import WinSDK
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32` {

        @frozen public struct Message: Sendable, Equatable, Hashable {

            public var window: UInt

            public var kind: Kind

            public var word: UInt

            public var long: Int

            public var time: UInt32

            @inlinable
            public init(window: UInt = 0, kind: Kind, word: UInt = 0, long: Int = 0, time: UInt32 = 0) {
                self.window = window
                self.kind = kind
                self.word = word
                self.long = long
                self.time = time
            }
        }
    }

    extension Microsoft.Windows.`32`.Message {

        @usableFromInline
        package init(_ message: MSG) {
            self.init(
                window: UInt(bitPattern: message.hwnd),
                kind: Kind(rawValue: message.message),
                word: UInt(message.wParam),
                long: Int(message.lParam),
                time: UInt32(message.time)
            )
        }

        @usableFromInline
        package var _message: MSG {
            var message = unsafe MSG()
            message.hwnd = unsafe HWND(bitPattern: window)
            message.message = UInt32(kind)
            message.wParam = WPARAM(word)
            message.lParam = LPARAM(long)
            message.time = DWORD(time)
            return message
        }
    }

    extension Microsoft.Windows.`32`.Message {

        @inlinable
        public var isQuit: Bool { kind == .quit }

        @inlinable
        @discardableResult
        public func translate() -> Bool {
            var message = _message
            return unsafe TranslateMessage(&message)
        }

        @inlinable
        @discardableResult
        public func dispatch() -> Int {
            var message = _message
            return Int(unsafe DispatchMessageW(&message))
        }
    }

#endif
