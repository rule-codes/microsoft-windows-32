#if File
    extension Microsoft.Windows32.Kernel.Process.Spawn.Credentials {

        public enum Accounts: Sendable, Equatable, Hashable {

            case local

            case named(Swift.String)
        }
    }

    extension Microsoft.Windows32.Kernel.Process.Spawn.Credentials.Accounts {

        public var name: Swift.String {
            switch self {
            case .local: "."
            case .named(let name): name
            }
        }
    }
#endif
