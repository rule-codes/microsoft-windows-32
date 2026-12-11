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

    extension Microsoft.Windows.`32`.Kernel.Lock.Range {
        @Suite struct Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Lock.Range.Test.Unit {
        @Test
        func `mapping range rounds the end to allocation granularity`() {
            let offset = Microsoft.Windows.`32`.Kernel.File.Offset(65_536)
            let length = Microsoft.Windows.`32`.Kernel.File.Size(1)
            let granularity = Memory.Allocation.system

            let range = Microsoft.Windows.`32`.Kernel.Lock.Range(
                forMappingAt: offset,
                length: length,
                granularity: granularity
            )

            let end = Microsoft.Windows.`32`.Kernel.File.Offset(granularity.underlying.align(up: Int64(65_537)))
            #expect(range == .bytes(start: offset, end: end))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Lock.Range.Test.`Edge Case` {
        @Test
        func `mapping range saturates an overflowing end`() {
            let offset = Microsoft.Windows.`32`.Kernel.File.Offset.max
            let length = Microsoft.Windows.`32`.Kernel.File.Size(1)

            let range = Microsoft.Windows.`32`.Kernel.Lock.Range(
                forMappingAt: offset,
                length: length,
                granularity: Memory.Allocation.system
            )

            #expect(range == .bytes(start: offset, end: .max))
        }
    }
#endif
