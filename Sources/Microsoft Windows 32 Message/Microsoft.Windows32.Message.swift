#if Message && os(Windows)
    public import WinSDK
    public import Microsoft_Windows_32

    extension Microsoft.Windows32 {

        @frozen public struct Message: Sendable, Equatable, Hashable {

            public var window: UInt

            public var kind: Kind

            public var word: UInt

            public var long: UInt

            public var time: UInt32

            @inlinable
            public init(window: UInt = 0, kind: Kind, word: UInt = 0, long: UInt = 0, time: UInt32 = 0) {
                self.window = window
                self.kind = kind
                self.word = word
                self.long = long
                self.time = time
            }
        }
    }

    extension Microsoft.Windows32.Message {

        @usableFromInline
        package init(_ message: MSG) {
            unsafe self.init(
                window: UInt(bitPattern: message.hwnd),
                kind: Kind(rawValue: message.message),
                word: UInt(message.wParam),
                long: UInt(bitPattern: Int(message.lParam)),
                time: UInt32(message.time)
            )
        }

        @usableFromInline
        package var _message: MSG {
            var message = unsafe MSG()
            unsafe message.hwnd = HWND(bitPattern: window)
            unsafe message.message = UInt32(kind)
            unsafe message.wParam = WPARAM(word)
            unsafe message.lParam = LPARAM(Int(bitPattern: long))
            unsafe message.time = DWORD(time)
            return unsafe message
        }
    }

    extension Microsoft.Windows32.Message {

        @inlinable
        public var isQuit: Bool { kind == .quit }

        @inlinable
        @discardableResult
        public func translate() -> Bool {
            var message = unsafe _message
            return unsafe TranslateMessage(&message)
        }

        @inlinable
        @discardableResult
        public func dispatch() -> UInt {
            var message = unsafe _message
            return UInt(bitPattern: Int(unsafe DispatchMessageW(&message)))
        }
    }

#endif
