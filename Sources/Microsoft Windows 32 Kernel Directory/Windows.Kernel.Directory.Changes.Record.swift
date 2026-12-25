#if Directory && os(Windows)
    extension Microsoft.Windows32.Kernel.Directory.Changes {

        public struct Record: Equatable {

            public let action: Action

            public let name: [UInt16]

            public init(action: Action, name: [UInt16]) {
                self.action = action
                self.name = name
            }
        }
    }
#endif
