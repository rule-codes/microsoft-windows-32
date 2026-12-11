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

    extension Microsoft.Windows.`32`.Kernel.IO.Write {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Write.Test.Unit {
        @Test
        func `IO.Write namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.IO.Write.self
        }

        @Test
        func `IO.Write.Error type alias exists`() {
            _ = Microsoft.Windows.`32`.Kernel.IO.Write.Error.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Write.Test.Unit {
        @Test
        func `write with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid
            let data: [UInt8] = [1, 2, 3, 4, 5]

            #expect(throws: Kernel.IO.Write.Error.self) {
                try data.withUnsafeBytes { bufferPtr in
                    _ = unsafe try Microsoft.Windows.`32`.Kernel.IO.Write.write(invalid, from: bufferPtr)
                }
            }
        }

        @Test
        func `pwrite with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid
            let data: [UInt8] = [1, 2, 3, 4, 5]

            #expect(throws: Kernel.IO.Write.Error.self) {
                try data.withUnsafeBytes { bufferPtr in
                    _ = unsafe try Microsoft.Windows.`32`.Kernel.IO.Write.pwrite(
                        invalid,
                        from: bufferPtr,
                        at: Kernel.File.Offset(0)
                    )
                }
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Write.Test.Unit {
        @Test
        func `write with empty buffer returns zero`() throws {

            let tempPath = "test_write_empty_\(GetCurrentProcessId()).tmp"
            defer { _ = tempPath.withCString(encodedAs: UTF16.self) { unsafe DeleteFileW($0) } }

            var utf16Path = Array(tempPath.utf16) + [0]
            let handle = utf16Path.withUnsafeMutableBufferPointer { pathPtr in
                unsafe CreateFileW(
                    pathPtr.baseAddress,
                    DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                    0,
                    nil,
                    DWORD(CREATE_ALWAYS),
                    DWORD(FILE_ATTRIBUTE_NORMAL),
                    nil
                )
            }
            guard let handle = unsafe handle, unsafe handle != INVALID_HANDLE_VALUE else { return }

            let descriptor = Kernel.Descriptor(_raw: UInt(bitPattern: handle))

            let emptyData: [UInt8] = []
            let bytesWritten = try emptyData.withUnsafeBytes { bufferPtr in
                unsafe try Microsoft.Windows.`32`.Kernel.IO.Write.write(descriptor, from: bufferPtr)
            }

            #expect(bytesWritten == 0)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Write.Test.EdgeCase {
        @Test
        func `Error type is Kernel.IO.Write.Error`() {
            let _: Microsoft.Windows.`32`.Kernel.IO.Write.Error.Type = Kernel.IO.Write.Error.self
        }
    }

#endif
