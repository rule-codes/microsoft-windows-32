#if Kernel
    import Microsoft_Windows_32_Kernel
    import Memory
    import Testing

    @Suite struct `Windows.Kernel.File.Size Tests` {
        @Test
        func `converts from pages, integers and deltas`() {
            #expect(Microsoft.Windows32.Kernel.File.Size.page(size: 4096) == Microsoft.Windows32.Kernel.File.Size(Int64(4096)))
            #expect(Microsoft.Windows32.Kernel.File.Size(pages: 2, pageSize: 4096) == Microsoft.Windows32.Kernel.File.Size(Int64(8192)))
            #expect(Microsoft.Windows32.Kernel.File.Size(exactly: UInt8(5)) == Microsoft.Windows32.Kernel.File.Size(Int64(5)))
            #expect(Microsoft.Windows32.Kernel.File.Size(5 as Int) == Microsoft.Windows32.Kernel.File.Size(Int64(5)))
            let delta = Microsoft.Windows32.Kernel.File.Delta(Int64(9))
            #expect(Microsoft.Windows32.Kernel.File.Size(delta) == Microsoft.Windows32.Kernel.File.Size(Int64(9)))
            #expect(Int(Microsoft.Windows32.Kernel.File.Size.kilobyte) == 1024)
        }

        @Test
        func `a size that does not fit in 64 signed bits is no size`() {
            #expect(Microsoft.Windows32.Kernel.File.Size(exactly: UInt64(Int64.max)) == Microsoft.Windows32.Kernel.File.Size(Int64.max))
            #expect(Microsoft.Windows32.Kernel.File.Size(exactly: UInt64(Int64.max) + 1) == nil)
            #expect(Microsoft.Windows32.Kernel.File.Size.page(size: UInt(Int64.max)) == Microsoft.Windows32.Kernel.File.Size(Int64.max))
            #expect(Microsoft.Windows32.Kernel.File.Size.page(size: UInt(Int64.max) + 1) == nil)
            #expect(Microsoft.Windows32.Kernel.File.Size(pages: 1, pageSize: UInt(Int64.max)) == Microsoft.Windows32.Kernel.File.Size(Int64.max))
            #expect(Microsoft.Windows32.Kernel.File.Size(pages: 2, pageSize: UInt(Int64.max)) == nil)
            #expect(Microsoft.Windows32.Kernel.File.Size(pages: 4, pageSize: UInt.max) == nil)
        }

        @Test
        func `a negative delta is no size`() {
            #expect(Microsoft.Windows32.Kernel.File.Size(Microsoft.Windows32.Kernel.File.Delta(Int64(0))) == Microsoft.Windows32.Kernel.File.Size(Int64(0)))
            #expect(Microsoft.Windows32.Kernel.File.Size(Microsoft.Windows32.Kernel.File.Delta(Int64(-1))) == nil)
        }

        @Test
        func `an aligned size stays, and one that cannot be rounded up is no size`() {
            let aligned = Microsoft.Windows32.Kernel.File.Size(Int64(1024))
            #expect(aligned.isAligned(to: .`512`))
            #expect(aligned.alignedUp(to: .`512`) == aligned)
            #expect(aligned.alignedDown(to: .`512`) == aligned)
            #expect(Microsoft.Windows32.Kernel.File.Size(Int64.max - 511).alignedUp(to: .`512`) == Microsoft.Windows32.Kernel.File.Size(Int64.max - 511))
            #expect(Microsoft.Windows32.Kernel.File.Size(Int64.max - 510).alignedUp(to: .`512`) == nil)
        }

        @Test
        func `only a size above zero is positive`() {
            #expect(Microsoft.Windows32.Kernel.File.Size(Int64(0)).isZero)
            #expect(!Microsoft.Windows32.Kernel.File.Size(Int64(0)).isPositive)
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
