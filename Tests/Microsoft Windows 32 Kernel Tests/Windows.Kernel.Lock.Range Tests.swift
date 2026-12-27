#if Kernel && os(Windows)
    import Testing

    @testable import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Clock
    import Microsoft_Windows_32_Kernel_Lock
    import Microsoft_Windows_32_Kernel_Console
    import Microsoft_Windows_32_Kernel_Directory
    import Microsoft_Windows_32_Kernel_Environment
    import Microsoft_Windows_32_Kernel_File
    import Microsoft_Windows_32_Kernel_IO
    import Microsoft_Windows_32_Kernel_Terminal
    import Microsoft_Windows_32_Kernel_Memory_Map
    import Microsoft_Windows_32_Kernel_Process
    import Microsoft_Windows_32_Kernel_Socket
    import Microsoft_Windows_32_Kernel_System
    import Microsoft_Windows_32_Kernel_Thread
    import Microsoft_Windows_32_Kernel_Time

    extension Microsoft.Windows32.Kernel.Lock.Range {
        @Suite struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension Microsoft.Windows32.Kernel.Lock.Range.Test.Unit {
        @Test
        func `mapping range rounds the end to allocation granularity`() {
            let offset = Microsoft.Windows32.Kernel.File.Offset(65_536)
            let length = Microsoft.Windows32.Kernel.File.Size(1)
            let granularity = Memory.Allocation.system

            let range = Microsoft.Windows32.Kernel.Lock.Range(
                forMappingAt: offset,
                length: length,
                granularity: granularity
            )

            let end = Microsoft.Windows32.Kernel.File.Offset(granularity.underlying.align(up: Int64(65_537)))
            #expect(range == .bytes(start: offset, end: end))
        }
    }

    extension Microsoft.Windows32.Kernel.Lock.Range.Test.`Edge Case` {
        @Test
        func `the length of a range over more than half the offsets fits`() {
            let range = Microsoft.Windows32.Kernel.Lock.Range.bytes(start: .init(-1), end: .max)
            let (_, _, low, high) = Microsoft.Windows32.Kernel.Lock.lockParameters(range: range)
            #expect(low == 0)
            #expect(high == 0x8000_0000)
        }

        @Test
        func `mapping range saturates an overflowing end`() {
            let offset = Microsoft.Windows32.Kernel.File.Offset.max
            let length = Microsoft.Windows32.Kernel.File.Size(1)

            let range = Microsoft.Windows32.Kernel.Lock.Range(
                forMappingAt: offset,
                length: length,
                granularity: Memory.Allocation.system
            )

            #expect(range == .bytes(start: offset, end: .max))
        }
    }
#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Memory
    import Memory_Allocation
    import Tagged
    import Testing

    @Suite struct `Windows.Kernel.Lock.Range Tests` {
        @Test
        func `a length from a start ends at their sum, capped at the maximum`() {
            #expect(Microsoft.Windows32.Kernel.Lock.Range.bytes(start: .init(10), length: .kilobyte) == .bytes(start: .init(10), end: .init(1034)))
            #expect(Microsoft.Windows32.Kernel.Lock.Range.bytes(start: .max, length: .kilobyte) == .bytes(start: .max, end: .max))
        }

        @Test
        func `a mapped range rounds its end up to the granularity`() {
            let range = Microsoft.Windows32.Kernel.Lock.Range(forMappingAt: .init(0), length: .kilobyte, granularity: .init(_unchecked: .`4096`))
            #expect(range == .bytes(start: .init(0), end: .init(4096)))
            let capped = Microsoft.Windows32.Kernel.Lock.Range(forMappingAt: .max, length: .kilobyte, granularity: .init(_unchecked: .`4096`))
            #expect(capped == .bytes(start: .max, end: .max))
            let rounded = Microsoft.Windows32.Kernel.Lock.Range(forMappingAt: .init(Int64.max - 1024), length: .init(1023), granularity: .init(_unchecked: .`4096`))
            #expect(rounded == .bytes(start: .init(Int64.max - 1024), end: .max))
        }

    }
#endif
