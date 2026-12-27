#if File
    import Product_Macro

    extension Microsoft.Windows32.Kernel.Process.Spawn {

        @Memberwise
        public struct Options: Sendable, Equatable, Hashable {

            public var console: Console = .inherited

            public var window: Window = .init()

            public var newGroup: Bool = false

            public var suspended: Bool = false

            public var credentials: Credentials?
        }
    }
#endif
