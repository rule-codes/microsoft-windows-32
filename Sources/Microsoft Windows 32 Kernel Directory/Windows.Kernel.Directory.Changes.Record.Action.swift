#if Directory && os(Windows)
    extension Microsoft.Windows32.Kernel.Directory.Changes.Record {

        public struct Action: RawRepresentable, Sendable, Hashable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Changes.Record.Action {

        public static let added = Self(rawValue: 1)

        public static let removed = Self(rawValue: 2)

        public static let modified = Self(rawValue: 3)

        public static let renamedFrom = Self(rawValue: 4)

        public static let renamedTo = Self(rawValue: 5)
    }
#endif
