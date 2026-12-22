#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Link.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Link.Error.notFound.description == "source not found")
            #expect(Microsoft.Windows32.Kernel.Link.Error.permission.description == "permission denied")
            #expect(Microsoft.Windows32.Kernel.Link.Error.exists.description == "link already exists")
            #expect(Microsoft.Windows32.Kernel.Link.Error.crossDevice.description == "cross-device link not allowed")
            #expect(Microsoft.Windows32.Kernel.Link.Error.isDirectory.description == "cannot link directories")
            #expect(Microsoft.Windows32.Kernel.Link.Error.notDirectory.description == "path component is not a directory")
            #expect(Microsoft.Windows32.Kernel.Link.Error.readOnly.description == "read-only filesystem")
            #expect(Microsoft.Windows32.Kernel.Link.Error.tooManyLinks.description == "too many links to file")
            #expect(Microsoft.Windows32.Kernel.Link.Error.noSpace.description == "no space left on device")
            #expect(Microsoft.Windows32.Kernel.Link.Error.loop.description == "too many symbolic links")
            #expect(Microsoft.Windows32.Kernel.Link.Error.nameTooLong.description == "path name too long")
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Link.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
