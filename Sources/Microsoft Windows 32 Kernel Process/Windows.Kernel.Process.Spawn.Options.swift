#if File
    extension Microsoft.Windows32.Kernel.Process.Spawn {

        public struct Options: Sendable, Equatable, Hashable {

            public var console: Console

            public var window: Window

            public var newGroup: Bool

            public var suspended: Bool

            public var credentials: Credentials?

            public init(
                console: Console = .inherited,
                window: Window = .init(),
                newGroup: Bool = false,
                suspended: Bool = false,
                credentials: Credentials? = nil
            ) {
                self.console = console
                self.window = window
                self.newGroup = newGroup
                self.suspended = suspended
                self.credentials = credentials
            }
        }
    }
#endif
