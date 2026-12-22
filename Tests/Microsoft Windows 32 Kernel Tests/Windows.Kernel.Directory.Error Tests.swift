#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Directory.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Directory.Error.notFound.description == "directory not found")
            #expect(Microsoft.Windows32.Kernel.Directory.Error.permission.description == "permission denied")
            #expect(Microsoft.Windows32.Kernel.Directory.Error.notDirectory.description == "not a directory")
            #expect(Microsoft.Windows32.Kernel.Directory.Error.tooManyOpenFiles.description == "too many open files")
            #expect(Microsoft.Windows32.Kernel.Directory.Error.io.description == "I/O error")
            #expect(Microsoft.Windows32.Kernel.Directory.Error.closed.description == "directory stream used after close")
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Directory.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
