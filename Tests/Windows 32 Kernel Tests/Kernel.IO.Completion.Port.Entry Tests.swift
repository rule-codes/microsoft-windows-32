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

    extension Kernel.IO.Completion.Port.Entry {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.IO.Completion.Port.Entry.Test.Unit {
        @Test
        func `Entry type exists`() {
            _ = Kernel.IO.Completion.Port.Entry.self
        }

        @Test
        func `Entry can be zero-initialized`() {
            let entry = Kernel.IO.Completion.Port.Entry()
            _ = entry
        }

        @Test
        func `Entry.Bytes type exists`() {
            _ = Kernel.IO.Completion.Port.Entry.Bytes.self
        }

        @Test
        func `Entry has bytes accessor`() {
            let entry = Kernel.IO.Completion.Port.Entry()
            _ = entry.bytes
        }

        @Test
        func `Entry has key accessor`() {
            let entry = Kernel.IO.Completion.Port.Entry()
            _ = entry.key
        }
    }

#endif
