#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.File.Handle Tests` {
        @Test
        func `keeps its mode and requirements`() {
            let handle = Microsoft.Windows32.Kernel.File.Handle(
                descriptor: Microsoft.Windows32.Kernel.Descriptor.invalid,
                direct: .buffered,
                requirements: .unknown(reason: .platformUnsupported)
            )
            let direct = handle.direct
            let requirements = handle.requirements
            #expect(direct == .buffered)
            #expect(requirements == .unknown(reason: .platformUnsupported))
        }

    }
#endif
