#if Directory && os(Windows)
    extension Microsoft.Windows32.Kernel.Directory.Changes {

        public enum Error: Swift.Error, Sendable, Hashable {

            case open(code: UInt32)

            case request(code: UInt32)

            case malformed
        }
    }
#endif
