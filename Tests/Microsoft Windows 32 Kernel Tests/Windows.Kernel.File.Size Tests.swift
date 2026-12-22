#if Kernel
    import Microsoft_Windows_32_Kernel
    import Memory
    import Testing

    @Suite struct `Windows.Kernel.File.Size Tests` {
        @Test
        func `converts from pages, integers and deltas`() {
            #expect(Microsoft.Windows32.Kernel.File.Size.page(size: 4096) == Microsoft.Windows32.Kernel.File.Size(Int64(4096)))
            #expect(Microsoft.Windows32.Kernel.File.Size(pages: 2, pageSize: 4096) == Microsoft.Windows32.Kernel.File.Size(Int64(8192)))
            #expect(Microsoft.Windows32.Kernel.File.Size(UInt8(5)) == Microsoft.Windows32.Kernel.File.Size(Int64(5)))
            #expect(Microsoft.Windows32.Kernel.File.Size(UInt64(6)) == Microsoft.Windows32.Kernel.File.Size(Int64(6)))
            let delta = Microsoft.Windows32.Kernel.File.Delta(Int64(9))
            #expect(Microsoft.Windows32.Kernel.File.Size(delta) == Microsoft.Windows32.Kernel.File.Size(Int64(9)))
            #expect(Int(Microsoft.Windows32.Kernel.File.Size.kilobyte) == 1024)
        }

        @Test
        func `aligns to a boundary`() {
            let size = Microsoft.Windows32.Kernel.File.Size(Int64(513))
            #expect(!size.isZero)
            #expect(size.isPositive)
            #expect(!size.isAligned(to: .`512`))
            #expect(size.alignedDown(to: .`512`) == Microsoft.Windows32.Kernel.File.Size(Int64(512)))
            #expect(size.alignedUp(to: .`512`) == Microsoft.Windows32.Kernel.File.Size(Int64(1024)))
        }

    }
#endif
