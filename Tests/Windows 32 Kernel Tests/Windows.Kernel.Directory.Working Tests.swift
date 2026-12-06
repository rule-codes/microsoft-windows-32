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
    import Clock
    import Random
    import CPU
    import Memory

    extension Microsoft.Windows.`32`.Kernel.Directory.Working {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Working.Test.Unit {
        @Test
        func `Directory.Working namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Directory.Working.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Working.Test.Unit {
        @Test
        func `get() returns non-empty path`() throws {
            let cwd = try Microsoft.Windows.`32`.Kernel.Directory.Working.get()
            #expect(!cwd.isEmpty)
        }

        @Test
        func `get(into:) works with buffer`() throws {
            var buffer = [UInt16](repeating: 0, count: 260)
            let length = try buffer.withUnsafeMutableBufferPointer { bufferPtr in
                try Microsoft.Windows.`32`.Kernel.Directory.Working.get(into: bufferPtr)
            }
            #expect(length > 0)
        }

        @Test
        func `get() result matches GetCurrentDirectoryW`() throws {
            let cwd = try Microsoft.Windows.`32`.Kernel.Directory.Working.get()

            var buffer = [WCHAR](repeating: 0, count: 260)
            let length = GetCurrentDirectoryW(DWORD(buffer.count), &buffer)

            #expect(length > 0)
            #expect(cwd.count == Int(length))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Working.Test.EdgeCase {
        @Test
        func `get(into:) with small buffer throws`() {
            var buffer = [UInt16](repeating: 0, count: 1)

            #expect(throws: Kernel.Directory.Working.Error.self) {
                try buffer.withUnsafeMutableBufferPointer { bufferPtr in
                    _ = try Microsoft.Windows.`32`.Kernel.Directory.Working.get(into: bufferPtr)
                }
            }
        }
    }

#endif
