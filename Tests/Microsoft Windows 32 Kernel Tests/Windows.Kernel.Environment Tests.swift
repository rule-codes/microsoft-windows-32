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

    extension Microsoft.Windows32.Kernel.Environment {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Environment.Test.Unit {
        @Test
        func `Environment namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Environment.self
        }
    }

    extension Microsoft.Windows32.Kernel.Environment.Test.Unit {
        @Test
        func `get PATH returns value`() {
            let name = Array("PATH".utf16) + [0]
            let result = name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                return unsafe Microsoft.Windows32.Kernel.Environment.get(name: wname)
            }

            #expect(result != nil)
            #expect(!result!.isEmpty)
        }

        @Test
        func `get nonexistent variable returns nil`() {
            let name = Array("NONEXISTENT_VAR_12345_\(GetCurrentProcessId())".utf16) + [0]
            let result = name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                return unsafe Microsoft.Windows32.Kernel.Environment.get(name: wname)
            }

            #expect(result == nil)
        }

        @Test
        func `get with buffer works`() throws {
            let name = Array("PATH".utf16) + [0]
            var buffer = [UInt16](repeating: 0, count: 32768)

            let length = try name.withUnsafeBufferPointer { namePtr in
                try buffer.withUnsafeMutableBufferPointer { bufferPtr in
                    let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    return unsafe try Microsoft.Windows32.Kernel.Environment.get(name: wname, into: bufferPtr)
                }
            }

            #expect(length > 0)
        }
    }

    extension Microsoft.Windows32.Kernel.Environment.Test.Unit {
        @Test
        func `set and get round-trip`() throws {
            let varName = "TEST_VAR_\(GetCurrentProcessId())"
            let varValue = "test_value_12345"

            let name = Array(varName.utf16) + [0]
            let value = Array(varValue.utf16) + [0]

            try name.withUnsafeBufferPointer { namePtr in
                try value.withUnsafeBufferPointer { valuePtr in
                    let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    let wvalue = unsafe UnsafeRawPointer(valuePtr.baseAddress!).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    unsafe try Microsoft.Windows32.Kernel.Environment.set(name: wname, value: wvalue)
                }
            }

            let result = name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                return unsafe Microsoft.Windows32.Kernel.Environment.get(name: wname)
            }

            #expect(result != nil)
            let resultString = Swift.String(decoding: result!, as: UTF16.self)
            #expect(resultString == varValue)

            try name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                unsafe try Microsoft.Windows32.Kernel.Environment.unset(name: wname)
            }
        }

        @Test
        func `unset removes variable`() throws {
            let varName = "TEST_UNSET_VAR_\(GetCurrentProcessId())"

            let name = Array(varName.utf16) + [0]
            let value = Array("value".utf16) + [0]

            try name.withUnsafeBufferPointer { namePtr in
                try value.withUnsafeBufferPointer { valuePtr in
                    let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    let wvalue = unsafe UnsafeRawPointer(valuePtr.baseAddress!).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    unsafe try Microsoft.Windows32.Kernel.Environment.set(name: wname, value: wvalue)
                }
            }

            try name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                unsafe try Microsoft.Windows32.Kernel.Environment.unset(name: wname)
            }

            let result = name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                return unsafe Microsoft.Windows32.Kernel.Environment.get(name: wname)
            }

            #expect(result == nil)
        }
    }

    extension Microsoft.Windows32.Kernel.Environment.Test.EdgeCase {
        @Test
        func `get reads a variable set to the empty text as empty`() throws {
            let name = Array("TEST_EMPTY_VAR_\(GetCurrentProcessId())".utf16) + [0]
            let value: [UInt16] = [0]

            try name.withUnsafeBufferPointer { namePtr in
                try value.withUnsafeBufferPointer { valuePtr in
                    let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    let wvalue = unsafe UnsafeRawPointer(valuePtr.baseAddress!).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    unsafe try Microsoft.Windows32.Kernel.Environment.set(name: wname, value: wvalue)
                }
            }

            let result = name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                return unsafe Microsoft.Windows32.Kernel.Environment.get(name: wname)
            }

            var buffer = [UInt16](repeating: 0, count: 8)
            let length = try name.withUnsafeBufferPointer { namePtr in
                try buffer.withUnsafeMutableBufferPointer { bufferPtr in
                    let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    return unsafe try Microsoft.Windows32.Kernel.Environment.get(name: wname, into: bufferPtr)
                }
            }

            #expect(result == [])
            #expect(length == 0)

            try name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                unsafe try Microsoft.Windows32.Kernel.Environment.unset(name: wname)
            }
        }

        @Test
        func `unset nonexistent variable succeeds`() throws {
            let varName = "NONEXISTENT_UNSET_\(GetCurrentProcessId())"
            let name = Array(varName.utf16) + [0]

            try name.withUnsafeBufferPointer { namePtr in
                let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                    to: WCHAR.self
                )
                unsafe try Microsoft.Windows32.Kernel.Environment.unset(name: wname)
            }
        }

        @Test
        func `get with small buffer throws`() {
            let name = Array("PATH".utf16) + [0]
            var buffer = [UInt16](repeating: 0, count: 1)

            #expect(throws: Kernel.Environment.Error.self) {
                try name.withUnsafeBufferPointer { namePtr in
                    try buffer.withUnsafeMutableBufferPointer { bufferPtr in
                        let wname = unsafe UnsafeRawPointer(namePtr.baseAddress!).assumingMemoryBound(
                            to: WCHAR.self
                        )
                        _ = unsafe try Microsoft.Windows32.Kernel.Environment.get(name: wname, into: bufferPtr)
                    }
                }
            }
        }

        @Test
        func `an empty buffer is too small for a value`() {
            let name = Array("PATH".utf16) + [0]
            #expect(throws: Kernel.Environment.Error.platform(Error::Error(code: .win32(DWORD(ERROR_INSUFFICIENT_BUFFER))))) {
                _ = try unsafe Kernel.Environment.get(name: name, into: UnsafeMutableBufferPointer(start: nil, count: 0))
            }
        }
    }

#endif
