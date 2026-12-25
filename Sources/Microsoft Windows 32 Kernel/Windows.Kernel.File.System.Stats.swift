#if Kernel
    extension Microsoft.Windows32.Kernel.File.System {

        public struct Stats: Sendable, Equatable, Hashable {

            public let available: UInt64

            public init(available: UInt64) {
                self.available = available
            }
        }
    }
#endif
