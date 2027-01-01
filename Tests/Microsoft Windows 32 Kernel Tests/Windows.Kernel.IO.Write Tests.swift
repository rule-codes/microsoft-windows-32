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
    import Cardinal
    import Error

    extension Microsoft.Windows32.Kernel.IO.Write {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write.Test.Unit {
        @Test
        func `IO.Write namespace exists`() {
            _ = Microsoft.Windows32.Kernel.IO.Write.self
        }

        @Test
        func `IO.Write.Error type alias exists`() {
            _ = Microsoft.Windows32.Kernel.IO.Write.Error.self
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write.Test.Unit {
        @Test
        func `write with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid
            let data: [UInt8] = [1, 2, 3, 4, 5]

            #expect(throws: Kernel.IO.Write.Error.self) {
                _ = try Microsoft.Windows32.Kernel.IO.Write.write(invalid, from: data.span.bytes)
            }
        }

        @Test
        func `pwrite with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid
            let data: [UInt8] = [1, 2, 3, 4, 5]

            #expect(throws: Kernel.IO.Write.Error.self) {
                _ = try Microsoft.Windows32.Kernel.IO.Write.pwrite(
                    invalid,
                    from: data.span.bytes,
                    at: Kernel.File.Offset(0)
                )
            }
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write.Test.Unit {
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
            let bytesWritten = try Microsoft.Windows32.Kernel.IO.Write.write(descriptor, from: emptyData.span.bytes)

            #expect(bytesWritten == 0)
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write.Test.Integration {

        @Test(.hang)
        func `a buffer of more than 4 GiB is written in part`() throws {
            let made = Room(committed: true)
            guard let room = made else {
                Issue.record("Could not take memory: \(GetLastError())")
                return
            }
            let bytes = unsafe RawSpan(_unsafeBytes: UnsafeRawBufferPointer(room.bytes))
            let handle = "NUL".withCString(encodedAs: UTF16.self) {
                unsafe CreateFileW($0, DWORD(GENERIC_WRITE), 0, nil, DWORD(OPEN_EXISTING), 0, nil)
            }
            try #require(unsafe handle != INVALID_HANDLE_VALUE)
            let written = try Kernel.IO.Write.write(Kernel.Descriptor(_raw: UInt(bitPattern: handle)), from: bytes)
            #expect(written == Cardinal(UInt(UInt32.max)))
        }

        @Test(.hang)
        func `pwrite of more than 4 GiB that cannot be read throws`() throws {
            let made = Room(committed: false)
            guard let room = made else {
                Issue.record("Could not reserve memory: \(GetLastError())")
                return
            }
            let bytes = unsafe RawSpan(_unsafeBytes: UnsafeRawBufferPointer(room.bytes))
            let handle = "test_pwrite_large_\(GetCurrentProcessId()).tmp".withCString(encodedAs: UTF16.self) {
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
            do throws(Kernel.IO.Write.Error) {
                _ = try Kernel.IO.Write.pwrite(file, from: bytes, at: Kernel.File.Offset(0))
                Issue.record("Memory that cannot be read was written")
            } catch {}
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Write.Test.EdgeCase {
        @Test
        func `Error type is Kernel.IO.Write.Error`() {
            let _: Microsoft.Windows32.Kernel.IO.Write.Error.Type = Kernel.IO.Write.Error.self
        }
    }

#endif
