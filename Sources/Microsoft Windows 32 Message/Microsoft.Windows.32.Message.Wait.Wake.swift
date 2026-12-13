#if Message && os(Windows)
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Message.Wait {

        @frozen public struct Wake: OptionSet, Sendable, Hashable {

            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Message.Wait.Wake {

        public static let all = Self(rawValue: 0x1CFF)

        public static let posted = Self(rawValue: 0x0008)

        public static let sent = Self(rawValue: 0x0040)

        public static let input = Self(rawValue: 0x1C07)

        public static let timer = Self(rawValue: 0x0010)

        public static let paint = Self(rawValue: 0x0020)
    }

    extension UInt32 {

        @inlinable
        public init(_ wake: Microsoft.Windows.`32`.Message.Wait.Wake) {
            self = wake.rawValue
        }
    }

#endif
