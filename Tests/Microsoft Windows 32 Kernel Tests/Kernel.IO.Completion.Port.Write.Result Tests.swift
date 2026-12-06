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
    import Error

    extension Kernel.IO.Completion.Port.Write.Result {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.IO.Completion.Port.Write.Result.Test.Unit {
        @Test
        func `Result type exists`() {
            _ = Kernel.IO.Completion.Port.Write.Result.self
        }

        @Test
        func `Result has pending case`() {
            let result = Kernel.IO.Completion.Port.Write.Result.pending
            if case .pending = result {

            } else {
                Issue.record("Expected .pending case")
            }
        }

        @Test
        func `Result has completed case`() {
            let result = Kernel.IO.Completion.Port.Write.Result.completed(bytes: 100)
            if case .completed(let bytes) = result {
                #expect(bytes == 100)
            } else {
                Issue.record("Expected .completed case")
            }
        }

        @Test
        func `Result is Sendable`() {
            let result: any Sendable = Kernel.IO.Completion.Port.Write.Result.pending
            #expect(result is Kernel.IO.Completion.Port.Write.Result)
        }

        @Test
        func `Result is Equatable`() {
            let a = Kernel.IO.Completion.Port.Write.Result.pending
            let b = Kernel.IO.Completion.Port.Write.Result.pending
            let c = Kernel.IO.Completion.Port.Write.Result.completed(bytes: 0)
            #expect(a == b)
            #expect(a != c)
        }
    }

#endif
