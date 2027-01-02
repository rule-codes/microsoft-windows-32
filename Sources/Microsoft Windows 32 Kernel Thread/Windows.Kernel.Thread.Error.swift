#if Kernel && os(Windows)

    public import Error
    public import WinSDK

    extension Microsoft.Windows32.Kernel.Thread {

        // UNFROZEN: a new way to fail joins as the package grows.
        public enum Error: Swift.Error, Sendable, Equatable, Hashable {

            case create(Error::Error)

            case index(Error::Error)

            case join(Error::Error)

            case description(Error::Error)

            case descriptionResult(HRESULT)

            case priority(Error::Error)
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .create(let error):
                return "thread create failed: \(error)"

            case .index(let error):
                return "thread index allocation failed: \(error)"

            case .join(let error):
                return "thread join failed: \(error)"

            case .description(let error):
                return "thread description failed: \(error)"

            case .descriptionResult(let result):
                return "thread description failed: HRESULT 0x\(Swift.String(UInt32(bitPattern: result), radix: 16))"

            case .priority(let error):
                return "thread priority failed: \(error)"
            }
        }
    }

#endif
