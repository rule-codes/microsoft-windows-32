#if Kernel && os(Windows)
    import WinSDK
    import Standard_Library_Extensions_Test_Support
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

    extension Microsoft.Windows32.Kernel.IO.Read {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Read.Test.Unit {
        @Test
        func `IO.Read namespace exists`() {
            _ = Microsoft.Windows32.Kernel.IO.Read.self
        }

        @Test
        func `IO.Read.Error type alias exists`() {
            _ = Microsoft.Windows32.Kernel.IO.Read.Error.self
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Read.Test.Unit {
        @Test
        func `read with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid
            var buffer = [UInt8](repeating: 0, count: 100)

            #expect(throws: Kernel.IO.Read.Error.self) {
                var span = buffer.mutableSpan
                var bytes = span.mutableBytes
                _ = try Microsoft.Windows32.Kernel.IO.Read.read(invalid, into: &bytes)
            }
        }

        @Test
        func `pread with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid
            var buffer = [UInt8](repeating: 0, count: 100)

            #expect(throws: Kernel.IO.Read.Error.self) {
                var span = buffer.mutableSpan
                var bytes = span.mutableBytes
                _ = try Microsoft.Windows32.Kernel.IO.Read.pread(
                    invalid,
                    into: &bytes,
                    at: Kernel.File.Offset(0)
                )
            }
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Read.Test.Unit {
        @Test
        func `read with empty buffer returns zero`() throws {

            let tempPath = "test_read_empty_\(GetCurrentProcessId()).tmp"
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

            var emptyBuffer: [UInt8] = []
            var span = emptyBuffer.mutableSpan
            var bytes = span.mutableBytes
            let bytesRead = try Microsoft.Windows32.Kernel.IO.Read.read(descriptor, into: &bytes)

            #expect(bytesRead == 0)
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Read.Test.Integration {

        @Test(.hang)
        func `a buffer of more than 4 GiB takes what there is`() throws {
            let made = Room(committed: true)
            guard let room = made else {
                Issue.record("Could not take memory: \(GetLastError())")
                return
            }
            var bytes = unsafe MutableRawSpan(_unsafeBytes: room.bytes)
            let data: [UInt8] = [1, 2, 3, 4, 5]

            let handle = "test_read_large_\(GetCurrentProcessId()).tmp".withCString(encodedAs: UTF16.self) {
                unsafe CreateFileW(
                    $0,
                    DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                    0,
                    nil,
                    DWORD(CREATE_ALWAYS),
                    DWORD(FILE_FLAG_DELETE_ON_CLOSE),
                    nil
                )
            }
            try #require(unsafe handle != INVALID_HANDLE_VALUE)
            let file = Kernel.Descriptor(_raw: UInt(bitPattern: handle))
            _ = try Kernel.IO.Write.write(file, from: data.span.bytes)
            let positioned = try Kernel.IO.Read.pread(file, into: &bytes, at: Kernel.File.Offset(2))
            #expect(positioned == 3)
            _ = try Kernel.File.Seek.seek(file, offset: 0, origin: .start)
            let read = try Kernel.IO.Read.read(file, into: &bytes)
            #expect(read == 5)

            let pipe = try Kernel.Pipe.pipe()
            _ = try Kernel.IO.Write.write(pipe.write, from: data.span.bytes)
            let piped = try Kernel.IO.Read.pipe(pipe.read, into: &bytes)
            #expect(piped == 5)
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Read.Test.EdgeCase {
        @Test
        func `Kernel.Descriptor.invalid is invalid`() {
            let invalid = Kernel.Descriptor.invalid
            let invalidIsValid = invalid.isValid
            #expect(!invalidIsValid)
        }
    }

#endif
