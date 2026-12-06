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

    extension Error::Error {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Error::Error.Test.Unit {
        @Test
        func `Error::Error namespace exists`() {
            _ = Error::Error.self
        }

        @Test
        func `Error::Error.Code type exists`() {
            _ = Error::Error.Code.self
        }
    }

    extension Error::Error.Test.Unit {
        @Test
        func `captureLastError returns Code`() {

            SetLastError(DWORD(ERROR_FILE_NOT_FOUND))

            let code = Error::Error.captureLastError()
            #expect(code.win32 == UInt32(ERROR_FILE_NOT_FOUND))
        }

        @Test
        func `captureLastError with no error returns success`() {
            SetLastError(0)

            let code = Error::Error.captureLastError()
            #expect(code.win32 == 0)
        }
    }

    extension Error::Error.Test.Unit {
        @Test
        func `Code.win32 creates correct code`() {
            let code = Error::Error.Code.win32(DWORD(ERROR_FILE_NOT_FOUND))
            #expect(code.win32 == DWORD(ERROR_FILE_NOT_FOUND))
        }
    }

    extension Error::Error.Test.EdgeCase {
        @Test
        func `captureLastError is non-destructive`() {
            SetLastError(DWORD(ERROR_ACCESS_DENIED))

            let code1 = Error::Error.captureLastError()
            let code2 = GetLastError()

            #expect(code1.win32 == code2)
        }
    }

#endif
