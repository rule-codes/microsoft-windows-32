#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.File.Clone.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.File.Clone.Error.notSupported.description == "Reflink not supported on this filesystem")
            #expect(Microsoft.Windows32.Kernel.File.Clone.Error.crossDevice.description == "Source and destination are on different devices")
            #expect(Microsoft.Windows32.Kernel.File.Clone.Error.sourceNotFound.description == "Source file not found")
            #expect(Microsoft.Windows32.Kernel.File.Clone.Error.destinationExists.description == "Destination already exists")
            #expect(Microsoft.Windows32.Kernel.File.Clone.Error.permissionDenied.description == "Permission denied")
            #expect(Microsoft.Windows32.Kernel.File.Clone.Error.isDirectory.description == "Source is a directory")
        }

        @Test
        func `names the failed operation of a platform error`() {
            let code = Error::Error.Code.win32(5)
            let error = Microsoft.Windows32.Kernel.File.Clone.Error.platform(code: code, operation: .copy)
            #expect(error.description.hasPrefix("Platform error win32(5) during "))
        }

    }
#endif
