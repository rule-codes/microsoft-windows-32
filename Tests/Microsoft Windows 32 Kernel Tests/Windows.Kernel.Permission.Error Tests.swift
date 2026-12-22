#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Permission.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Permission.Error.forbidden.description == "permission denied")
            #expect(Microsoft.Windows32.Kernel.Permission.Error.notPermitted.description == "operation not permitted")
            #expect(Microsoft.Windows32.Kernel.Permission.Error.readOnlyFilesystem.description == "read-only filesystem")
        }

    }
#endif
