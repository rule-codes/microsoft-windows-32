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

    extension Microsoft.Windows.`32`.Kernel.File.Seek {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek.Test.Unit {
        @Test
        func `Seek namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.File.Seek.self
        }

        @Test
        func `Seek.Error type alias exists`() {
            _ = Microsoft.Windows.`32`.Kernel.File.Seek.Error.self
        }

        @Test
        func `Seek.Origin type alias exists`() {
            _ = Microsoft.Windows.`32`.Kernel.File.Seek.Origin.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek.Test.Unit {
        @Test
        func `Origin.start exists`() {
            let origin = Kernel.File.Seek.Origin.start
            #expect(origin == .start)
        }

        @Test
        func `Origin.current exists`() {
            let origin = Kernel.File.Seek.Origin.current
            #expect(origin == .current)
        }

        @Test
        func `Origin.end exists`() {
            let origin = Kernel.File.Seek.Origin.end
            #expect(origin == .end)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek.Test.Unit {
        @Test
        func `Origin.start converts to FILE_BEGIN`() {
            let origin = Kernel.File.Seek.Origin.start
            #expect(origin.windowsMoveMethod == DWORD(FILE_BEGIN))
        }

        @Test
        func `Origin.current converts to FILE_CURRENT`() {
            let origin = Kernel.File.Seek.Origin.current
            #expect(origin.windowsMoveMethod == DWORD(FILE_CURRENT))
        }

        @Test
        func `Origin.end converts to FILE_END`() {
            let origin = Kernel.File.Seek.Origin.end
            #expect(origin.windowsMoveMethod == DWORD(FILE_END))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek.Test.Unit {
        @Test
        func `seek with invalid descriptor throws`() {
            let invalid = Kernel.Descriptor.invalid

            #expect(throws: Kernel.File.Seek.Error.self) {
                _ = try Microsoft.Windows.`32`.Kernel.File.Seek.seek(invalid, offset: 0, origin: .start)
            }
        }

        @Test
        func `tell with invalid descriptor throws`() {
            let invalid = Kernel.Descriptor.invalid

            #expect(throws: Kernel.File.Seek.Error.self) {
                _ = try Microsoft.Windows.`32`.Kernel.File.Seek.tell(invalid)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek.Test.EdgeCase {
        @Test
        func `Error.invalidDescriptor exists`() {
            let error = Kernel.File.Seek.Error.invalidDescriptor
            #expect(error == .invalidDescriptor)
        }

        @Test
        func `Error.negativeOffset exists`() {
            let error = Kernel.File.Seek.Error.negativeOffset
            #expect(error == .negativeOffset)
        }

        @Test
        func `Error.notSeekable exists`() {
            let error = Kernel.File.Seek.Error.notSeekable
            #expect(error == .notSeekable)
        }
    }

#endif
