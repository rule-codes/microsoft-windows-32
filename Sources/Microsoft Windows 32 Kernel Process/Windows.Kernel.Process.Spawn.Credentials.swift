#if File
    extension Microsoft.Windows32.Kernel.Process.Spawn {

        public struct Credentials: Sendable, Equatable, Hashable {

            public var user: Swift.String

            public var domain: Swift.String?

            public var password: Password

            public var loadsProfile: Bool

            public init(user: Swift.String, domain: Swift.String? = nil, password: Password, loadsProfile: Bool = false) {
                self.user = user
                self.domain = domain
                self.password = password
                self.loadsProfile = loadsProfile
            }
        }
    }
#endif
