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

    extension Microsoft.Windows.`32`.Kernel.IO.Read {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read.Test.Unit {
        @Test
        func `IO.Read namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.IO.Read.self
        }

        @Test
        func `IO.Read.Error type alias exists`() {
            _ = Microsoft.Windows.`32`.Kernel.IO.Read.Error.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read.Test.Unit {
        @Test
        func `read with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid
            var buffer = [UInt8](repeating: 0, count: 100)

            #expect(throws: Kernel.IO.Read.Error.self) {
                try buffer.withUnsafeMutableBytes { bufferPtr in
                    _ = try Microsoft.Windows.`32`.Kernel.IO.Read.read(invalid, into: bufferPtr)
                }
            }
        }

        @Test
        func `pread with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid
            var buffer = [UInt8](repeating: 0, count: 100)

            #expect(throws: Kernel.IO.Read.Error.self) {
                try buffer.withUnsafeMutableBytes { bufferPtr in
                    _ = try Microsoft.Windows.`32`.Kernel.IO.Read.pread(
                        invalid,
                        into: bufferPtr,
                        at: Kernel.File.Offset(0)
                    )
                }
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read.Test.Unit {
        @Test
        func `read with empty buffer returns zero`() throws {

            let tempPath = "test_read_empty_\(GetCurrentProcessId()).tmp"
            defer { _ = tempPath.withCString(encodedAs: UTF16.self) { DeleteFileW($0) } }

            var utf16Path = Array(tempPath.utf16) + [0]
            let handle = utf16Path.withUnsafeMutableBufferPointer { pathPtr in
                CreateFileW(
                    pathPtr.baseAddress,
                    DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                    0,
                    nil,
                    DWORD(CREATE_ALWAYS),
                    DWORD(FILE_ATTRIBUTE_NORMAL),
                    nil
                )
            }
            guard let handle, handle != INVALID_HANDLE_VALUE else { return }

            let descriptor = Kernel.Descriptor(_raw: UInt(bitPattern: handle))

            var emptyBuffer: [UInt8] = []
            let bytesRead = try emptyBuffer.withUnsafeMutableBytes { bufferPtr in
                try Microsoft.Windows.`32`.Kernel.IO.Read.read(descriptor, into: bufferPtr)
            }

            #expect(bytesRead == 0)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Read.Test.EdgeCase {
        @Test
        func `Kernel.Descriptor.invalid is invalid`() {
            let invalid = Kernel.Descriptor.invalid
            let invalidIsValid = invalid.isValid
            #expect(!invalidIsValid)
        }
    }

#endif
