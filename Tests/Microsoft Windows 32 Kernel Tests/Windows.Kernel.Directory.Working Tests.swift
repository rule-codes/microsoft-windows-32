#if Directory && os(Windows)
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

    extension Microsoft.Windows32.Kernel.Directory.Working {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Working.Test.Unit {
        @Test
        func `Directory.Working namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Directory.Working.self
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Working.Test.Unit {
        @Test
        func `get() returns non-empty path`() throws {
            let cwd = try Microsoft.Windows32.Kernel.Directory.Working.get()
            #expect(!cwd.isEmpty)
        }

        @Test
        func `get(into:) works with buffer`() throws {
            var buffer = [UInt16](repeating: 0, count: 260)
            var span = buffer.mutableSpan
            let length = try Microsoft.Windows32.Kernel.Directory.Working.get(into: &span)
            #expect(length > 0)
        }

        @Test
        func `get() result matches GetCurrentDirectoryW`() throws {
            let cwd = try Microsoft.Windows32.Kernel.Directory.Working.get()

            var buffer = [WCHAR](repeating: 0, count: 260)
            let length = unsafe GetCurrentDirectoryW(DWORD(buffer.count), &buffer)

            #expect(length > 0)
            #expect(cwd.count == Int(length))
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Working.Test.EdgeCase {
        @Test
        func `get(into:) with small buffer throws`() {
            var buffer = [UInt16](repeating: 0, count: 1)

            #expect(throws: Kernel.Directory.Working.Error.self) {
                var span = buffer.mutableSpan
                _ = try Microsoft.Windows32.Kernel.Directory.Working.get(into: &span)
            }
        }

        @Test
        func `an empty buffer is too small for the working directory`() {
            var buffer: [UInt16] = []
            #expect(throws: Kernel.Directory.Working.Error.self) {
                var span = buffer.mutableSpan
                _ = try Kernel.Directory.Working.get(into: &span)
            }
        }
    }

#endif
