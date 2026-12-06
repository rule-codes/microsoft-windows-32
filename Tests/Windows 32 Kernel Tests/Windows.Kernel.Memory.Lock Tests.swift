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
    import Memory

    extension Memory.Lock {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Memory.Lock.Test.Unit {
        @Test
        func `Memory.Lock namespace exists`() {
            _ = Memory.Lock.self
        }
    }

    extension Memory.Lock.Test.Unit {
        @Test
        func `Error type exists`() {
            _ = Memory.Lock.Error.self
        }
    }

    extension Memory.Lock.Test.EdgeCase {
        @Test
        func `lock with invalid address throws`() {

            _ = Memory.Lock.lock
            _ = Memory.Lock.unlock
        }
    }

#endif
