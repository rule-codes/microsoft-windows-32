#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Descriptor.Validity.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Descriptor.Validity.Error.invalid.description == "invalid handle")
            #expect(Microsoft.Windows32.Kernel.Descriptor.Validity.Error.limit(.process).description == "too many open handles in process")
        }

    }
#endif
