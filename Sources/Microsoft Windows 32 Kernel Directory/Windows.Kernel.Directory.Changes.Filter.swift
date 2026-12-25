#if Directory && os(Windows)
    extension Microsoft.Windows32.Kernel.Directory.Changes {

        public struct Filter: OptionSet, Sendable, Hashable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Changes.Filter {

        public static let fileName = Self(rawValue: 0x0000_0001)

        public static let directoryName = Self(rawValue: 0x0000_0002)

        public static let attributes = Self(rawValue: 0x0000_0004)

        public static let size = Self(rawValue: 0x0000_0008)

        public static let lastWrite = Self(rawValue: 0x0000_0010)

        public static let lastAccess = Self(rawValue: 0x0000_0020)

        public static let creation = Self(rawValue: 0x0000_0040)

        public static let security = Self(rawValue: 0x0000_0100)
    }
#endif
