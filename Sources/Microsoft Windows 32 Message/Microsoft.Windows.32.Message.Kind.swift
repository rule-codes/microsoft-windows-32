#if Message && os(Windows)
    internal import WinSDK
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Message {

        @frozen public struct Kind: Sendable, Hashable, RawRepresentable {

            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Message.Kind {

        public static let quit = Self(rawValue: UInt32(WM_QUIT))

        public static let user = Self(rawValue: UInt32(WM_USER))

        public static let application = Self(rawValue: UInt32(WM_APP))
    }

    extension UInt32 {

        @inlinable
        public init(_ kind: Microsoft.Windows.`32`.Message.Kind) {
            self = kind.rawValue
        }
    }

#endif
