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

    extension Microsoft.Windows.`32`.Kernel.File.Flush {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Flush.Test.Unit {
        @Test
        func `Sync namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.File.Flush.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Flush.Test.Unit {
        @Test
        func `sync with invalid descriptor throws`() {
            let invalid = Kernel.Descriptor.invalid

            #expect(throws: Kernel.File.Flush.Error.self) {
                try Microsoft.Windows.`32`.Kernel.File.Flush.flush(invalid)
            }
        }

        @Test
        func `datasync with invalid descriptor throws`() {
            let invalid = Kernel.Descriptor.invalid

            #expect(throws: Kernel.File.Flush.Error.self) {
                try Microsoft.Windows.`32`.Kernel.File.Flush.flushData(invalid)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Flush.Test.EdgeCase {
        @Test
        func `flushData is alias for flush on Windows`() {

            let invalid = Kernel.Descriptor.invalid
            #expect(throws: Kernel.File.Flush.Error.self) {
                try Microsoft.Windows.`32`.Kernel.File.Flush.flush(invalid)
            }
            let invalid2 = Kernel.Descriptor.invalid
            #expect(throws: Kernel.File.Flush.Error.self) {
                try Microsoft.Windows.`32`.Kernel.File.Flush.flushData(invalid2)
            }
        }
    }

#endif
