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
    import Path
    import Clock
    import Random
    import CPU
    import Memory

    extension Microsoft.Windows.`32`.Kernel.Pipe {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Test.Unit {
        @Test
        func `Pipe namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Pipe.self
        }

        @Test
        func `Pipe.Descriptors type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Pipe.Descriptors.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Test.Unit {
        @Test
        func `pipe() returns valid Descriptors`() throws {
            let descriptors = try Microsoft.Windows.`32`.Kernel.Pipe.pipe()

            let readIsValid = descriptors.read.isValid
            #expect(readIsValid)
            let writeIsValid = descriptors.write.isValid
            #expect(writeIsValid)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Test.EdgeCase {
        @Test
        func `create and close many pipes`() throws {
            for _ in 0..<100 {
                _ = try Microsoft.Windows.`32`.Kernel.Pipe.pipe()

            }
        }
    }

#endif
