#if Kernel && os(Windows)
    public import Cardinal
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        public struct Limits: Sendable, Hashable {

            package let least: UInt32

            package let greatest: UInt32

            public init(least: Cardinal, greatest: Cardinal) throws(Microsoft.Windows32.Kernel.Thread.Pool.Error) {
                guard
                    let least = UInt32(exactly: UInt(least)),
                    let greatest = UInt32(exactly: UInt(greatest)),
                    greatest > 0,
                    least <= greatest
                else {
                    throw .limit(Error::Error(code: .win32(DWORD(ERROR_INVALID_PARAMETER))))
                }
                self.least = least
                self.greatest = greatest
            }
        }
    }

#endif
