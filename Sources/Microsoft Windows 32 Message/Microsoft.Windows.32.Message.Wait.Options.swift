#if Message && os(Windows)
    internal import WinSDK
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Message.Wait {

        @frozen public struct Options: OptionSet, Sendable, Hashable {

            public let rawValue: UInt32

            @inlinable
            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Message.Wait.Options {

        public static let input = Self(rawValue: UInt32(MWMO_INPUTAVAILABLE))

        public static let alertable = Self(rawValue: UInt32(MWMO_ALERTABLE))

        public static let every = Self(rawValue: UInt32(MWMO_WAITALL))
    }

    extension UInt32 {

        @inlinable
        public init(_ options: Microsoft.Windows.`32`.Message.Wait.Options) {
            self = options.rawValue
        }
    }

#endif
