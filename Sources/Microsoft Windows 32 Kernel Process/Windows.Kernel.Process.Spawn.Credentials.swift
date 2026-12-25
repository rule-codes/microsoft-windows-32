#if File
    extension Microsoft.Windows32.Kernel.Process.Spawn {

        public struct Credentials: Sendable, Equatable, Hashable {

            public var user: Swift.String

            public var accounts: Accounts

            public var password: Password

            public var loadsProfile: Bool

            public init(user: Swift.String, accounts: Accounts = .local, password: Password, loadsProfile: Bool = false) {
                self.user = user
                self.accounts = accounts
                self.password = password
                self.loadsProfile = loadsProfile
            }
        }
    }
#endif
