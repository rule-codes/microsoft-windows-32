#if Kernel
    public import Path
    public import String

    extension Microsoft.Windows32.Kernel.File.Direct {

        @frozen public enum Requirements: Sendable, Equatable {

            case known(Alignment)

            case unknown(reason: Reason)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Direct.Requirements {

        public init(_ path: borrowing Path.Borrowed) {
            self = .unknown(reason: .sectorSizeUndetermined)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Direct.Requirements: Swift.Hashable {}
#endif
