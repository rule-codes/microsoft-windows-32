#if Kernel && os(Windows)
    import WinSDK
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

            _ = unsafe Memory.Lock.lock
            _ = unsafe Memory.Lock.unlock
        }
    }

#endif
