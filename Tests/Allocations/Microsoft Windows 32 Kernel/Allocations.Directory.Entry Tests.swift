#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Microsoft_Windows_32_Kernel
    import Testing

    extension Allocations {
        private static let terminated: [UInt16] = [0x61, 0]

        @Test
        func `a directory entry keeps a terminated name without a copy`() {
            Self.record("Microsoft.Windows32.Kernel.Directory.Entry.init(rawName:inode:type:)", expected: 0) {
                Benchmark.consume(Microsoft.Windows32.Kernel.Directory.Entry(rawName: Self.terminated))
            }
        }
    }
#endif
