#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Memory
    import Testing

    @Suite struct `Windows.Kernel.File.Direct.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.File.Direct.Error.notSupported.description == "Direct I/O not supported")
            #expect(Microsoft.Windows32.Kernel.File.Direct.Error.modeChange.description == "Failed to change cache mode")
            #expect(Microsoft.Windows32.Kernel.File.Direct.Error.invalidHandle.description == "Invalid file handle")
        }

        @Test
        func `describes the misaligned and platform cases`() {
            let alignment = Memory.Alignment.`512`
            #expect(Microsoft.Windows32.Kernel.File.Direct.Error.misalignedOffset(offset: 3, required: alignment).description.hasPrefix("File offset 3 not aligned"))
            #expect(Microsoft.Windows32.Kernel.File.Direct.Error.invalidLength(length: 7, requiredMultiple: alignment).description.hasPrefix("Length 7 is not a multiple"))
            var byte: UInt8 = 0
            withUnsafeMutablePointer(to: &byte) { pointer in
                let address = unsafe Memory.Address(UnsafeMutableRawPointer(pointer))
                #expect(Microsoft.Windows32.Kernel.File.Direct.Error.misalignedBuffer(address: address, required: alignment).description == "Buffer address \(address) not aligned to 512")
            }
            let code = Error::Error.Code.win32(5)
            #expect(Microsoft.Windows32.Kernel.File.Direct.Error.platform(code: code, operation: .read).description == "Platform error \(code) during read")
        }

    }
#endif
