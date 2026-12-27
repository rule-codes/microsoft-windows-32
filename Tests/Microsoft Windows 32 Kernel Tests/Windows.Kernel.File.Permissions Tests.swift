#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.File.Permissions Tests` {
        @Test
        func `combine, mask and invert their bits`() {
            var mode: Microsoft.Windows32.Kernel.File.Permissions = 0o400
            mode |= .ownerWrite
            #expect(mode == .ownerReadWrite)
            #expect(mode & .ownerRead == .ownerRead)
            #expect((~mode).rawValue == ~0o600)
            #expect((mode | .groupRead).rawValue == 0o640)
        }

        @Test
        func `describes the nine permission bits`() {
            #expect(Microsoft.Windows32.Kernel.File.Permissions.standard.description == "rw-r--r--")
            #expect(Microsoft.Windows32.Kernel.File.Permissions.executable.description == "rwxr-xr-x")
            #expect(Microsoft.Windows32.Kernel.File.Permissions.none.description == "---------")
            #expect((Microsoft.Windows32.Kernel.File.Permissions.ownerAll | .groupAll | .otherAll).description == "rwxrwxrwx")
        }

    }
#endif
