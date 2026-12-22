#if Kernel
    import Microsoft_Windows_32_Kernel
    import Path
    import String
    import Cardinal
    import Testing

    @Suite struct `Windows.Kernel.File.Direct.Requirements Tests` {
        #if !os(Windows)
            @Test
            func `a path alone does not determine the sector size`() {
                let bytes: [UInt8] = [0x61, 0]
                bytes.withUnsafeBufferPointer { buffer in
                    guard let base = buffer.baseAddress else { return }
                    let path = unsafe Path.Borrowed(base, count: 1)
                    let requirements = Microsoft.Windows32.Kernel.File.Direct.Requirements(path)
                    #expect(requirements == .unknown(reason: .sectorSizeUndetermined))
                }
            }
        #endif

    }
#endif
