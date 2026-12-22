#if Clock
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Lock
    import Clock
    import Testing

    @Suite struct `Windows.Kernel.Lock.Token Tests` {
        #if !os(Windows)
            @Test
            func `releases once and can be dropped unreleased`() throws {
                var token = try Microsoft.Windows32.Kernel.Lock.Token(descriptor: Microsoft.Windows32.Kernel.Descriptor.invalid, kind: .shared)
                try token.release()
                try token.release()
                _ = try Microsoft.Windows32.Kernel.Lock.Token(descriptor: Microsoft.Windows32.Kernel.Descriptor.invalid, kind: .exclusive, acquire: .try)
            }
        #endif

        @Test
        func `a deadline that has passed times out`() throws {
            #expect(throws: Microsoft.Windows32.Kernel.Lock.Error.timedOut) {
                _ = try Microsoft.Windows32.Kernel.Lock.Token(
                    descriptor: Microsoft.Windows32.Kernel.Descriptor.invalid,
                    kind: .shared,
                    acquire: .deadline(Clock.Continuous.Instant(offset: .zero))
                )
            }
        }

    }
#endif
