#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Unsafe.Buffer.Pointer+nonEmptyBaseAddress Tests` {
        @Test
        func `gives the base address of a buffer that has elements`() {
            var words: [UInt16] = [1, 2]
            words.withUnsafeBufferPointer { buffer in
                #expect(unsafe buffer.nonEmptyBaseAddress.pointee == 1)
            }
            words.withUnsafeMutableBufferPointer { buffer in
                #expect(unsafe buffer.nonEmptyBaseAddress.pointee == 1)
            }
            words.withUnsafeBytes { buffer in
                #expect(unsafe buffer.nonEmptyBaseAddress == buffer.baseAddress)
            }
        }

    }
#endif
