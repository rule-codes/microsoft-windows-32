#if Kernel && os(Windows)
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

    extension Error::Error.Code {
        @Suite
        struct Test {
            @Suite struct Unit {}
        }
    }

    extension Error::Error.Code.Test.Unit {
        @Test
        func `isNotFound matches ERROR_FILE_NOT_FOUND and ERROR_PATH_NOT_FOUND`() {
            #expect(Error::Error.Code.Windows.ERROR_FILE_NOT_FOUND.isNotFound)
            #expect(Error::Error.Code.Windows.ERROR_PATH_NOT_FOUND.isNotFound)
            #expect(!Error::Error.Code.Windows.ERROR_ACCESS_DENIED.isNotFound)
        }

        @Test
        func `isPermissionDenied matches ERROR_ACCESS_DENIED`() {
            #expect(Error::Error.Code.Windows.ERROR_ACCESS_DENIED.isPermissionDenied)
            #expect(!Error::Error.Code.Windows.ERROR_FILE_NOT_FOUND.isPermissionDenied)
        }

        @Test
        func `isAccessDenied trampolines to isPermissionDenied`() {
            #expect(Error::Error.Code.Windows.ERROR_ACCESS_DENIED.isAccessDenied)
            #expect(!Error::Error.Code.Windows.ERROR_FILE_NOT_FOUND.isAccessDenied)
        }

        @Test
        func `isReadOnly matches ERROR_WRITE_PROTECT`() {
            #expect(Error::Error.Code.Windows.ERROR_WRITE_PROTECT.isReadOnly)
            #expect(!Error::Error.Code.Windows.ERROR_FILE_NOT_FOUND.isReadOnly)
        }

        @Test
        func `isNoSpace matches ERROR_DISK_FULL`() {
            #expect(Error::Error.Code.Windows.ERROR_DISK_FULL.isNoSpace)
            #expect(!Error::Error.Code.Windows.ERROR_FILE_NOT_FOUND.isNoSpace)
        }

        @Test
        func `isNotDirectory matches ERROR_DIRECTORY`() {
            #expect(Error::Error.Code.Windows.ERROR_DIRECTORY.isNotDirectory)
            #expect(!Error::Error.Code.Windows.ERROR_FILE_NOT_FOUND.isNotDirectory)
        }

        @Test
        func `isInvalidPath matches ERROR_INVALID_NAME, ERROR_BAD_PATHNAME, ERROR_INVALID_DRIVE`() {
            #expect(Error::Error.Code.Windows.ERROR_INVALID_NAME.isInvalidPath)
            #expect(Error::Error.Code.Windows.ERROR_BAD_PATHNAME.isInvalidPath)
            #expect(Error::Error.Code.Windows.ERROR_INVALID_DRIVE.isInvalidPath)
            #expect(!Error::Error.Code.Windows.ERROR_FILE_NOT_FOUND.isInvalidPath)
        }

        @Test
        func `isNetworkNotFound matches ERROR_BAD_NETPATH and ERROR_BAD_NET_NAME`() {
            #expect(Error::Error.Code.Windows.ERROR_BAD_NETPATH.isNetworkNotFound)
            #expect(Error::Error.Code.Windows.ERROR_BAD_NET_NAME.isNetworkNotFound)
            #expect(!Error::Error.Code.Windows.ERROR_FILE_NOT_FOUND.isNetworkNotFound)
        }
    }

#endif
