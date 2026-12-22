#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Descriptor.Validity.Error.Limit Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Descriptor.Validity.Error.Limit.process.description == "too many open handles in process")
            #expect(Microsoft.Windows32.Kernel.Descriptor.Validity.Error.Limit.system.description == "too many open handles in system")
        }

    }
#endif
