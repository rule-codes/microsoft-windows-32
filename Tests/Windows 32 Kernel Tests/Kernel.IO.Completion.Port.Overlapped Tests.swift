#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @testable import Windows_32_Kernel
    import Windows_32_Kernel_Clock
    import Windows_32_Kernel_Lock
    import Windows_32_Kernel_Console
    import Windows_32_Kernel_Directory
    import Windows_32_Kernel_Environment
    import Windows_32_Kernel_File
    import Windows_32_Kernel_IO
    import Windows_32_Kernel_Terminal
    import Windows_32_Kernel_Memory_Map
    import Windows_32_Kernel_Process
    import Windows_32_Kernel_Socket
    import Windows_32_Kernel_System
    import Windows_32_Kernel_Thread
    import Windows_32_Kernel_Time
    import Error

    extension Kernel.IO.Completion.Port.Overlapped {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.IO.Completion.Port.Overlapped.Test.Unit {
        @Test
        func `Overlapped type exists`() {
            _ = Kernel.IO.Completion.Port.Overlapped.self
        }

        @Test
        func `Overlapped can be zero-initialized`() {
            let overlapped = Kernel.IO.Completion.Port.Overlapped()
            _ = overlapped
        }

        @Test
        func `Overlapped offset property exists`() {
            var overlapped = Kernel.IO.Completion.Port.Overlapped()
            overlapped.offset = 1234
            #expect(overlapped.offset == 1234)
        }

        @Test
        func `Overlapped offset handles large values`() {
            var overlapped = Kernel.IO.Completion.Port.Overlapped()
            let largeValue: Int64 = 0x1_0000_0000
            overlapped.offset = largeValue
            #expect(overlapped.offset == largeValue)
        }
    }

    extension Kernel.IO.Completion.Port.Overlapped.Test.EdgeCase {
        @Test
        func `Overlapped offset handles max Int64`() {
            var overlapped = Kernel.IO.Completion.Port.Overlapped()
            overlapped.offset = Int64.max
            #expect(overlapped.offset == Int64.max)
        }

        @Test
        func `Overlapped offset handles zero`() {
            var overlapped = Kernel.IO.Completion.Port.Overlapped()
            overlapped.offset = 0
            #expect(overlapped.offset == 0)
        }
    }

#endif
