#if File
    extension Microsoft.Windows32.Kernel.Process.Spawn {

        public struct Window: Sendable, Equatable, Hashable {

            public var show: Show?

            public var title: Swift.String?

            public init(show: Show? = nil, title: Swift.String? = nil) {
                self.show = show
                self.title = title
            }
        }
    }
#endif
