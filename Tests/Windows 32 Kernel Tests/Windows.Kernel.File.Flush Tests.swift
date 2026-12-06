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
