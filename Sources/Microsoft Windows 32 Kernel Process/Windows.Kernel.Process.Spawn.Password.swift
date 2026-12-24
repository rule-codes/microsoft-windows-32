#if File
    extension Microsoft.Windows32.Kernel.Process.Spawn {

        public struct Password: Sendable, Equatable, Hashable {

            internal let units: [UInt16]

            public init(_ text: Swift.String) {
                self.units = Array(text.utf16)
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Process.Spawn.Password: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {

        public var description: Swift.String { "<redacted>" }

        public var debugDescription: Swift.String { "<redacted>" }

        public var customMirror: Mirror { Mirror(self, children: EmptyCollection<Mirror.Child>()) }
    }
#endif
