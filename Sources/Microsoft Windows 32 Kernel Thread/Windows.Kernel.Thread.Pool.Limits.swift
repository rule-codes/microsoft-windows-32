#if Kernel && os(Windows)
    public import Cardinal

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        public struct Limits: Sendable, Hashable {

            package let least: UInt32

            package let greatest: UInt32

            public init(least: Cardinal, greatest: Cardinal) {
                precondition(greatest >= .one, "a thread pool runs at least one thread")
                precondition(least <= greatest, "a thread pool's least count of threads is above its greatest")
                self.least = UInt32(UInt(least))
                self.greatest = UInt32(UInt(greatest))
            }
        }
    }

#endif
