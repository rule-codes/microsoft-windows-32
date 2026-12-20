#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Process {

        @inlinable
        public static func getCurrentId() -> UInt32 {
            GetCurrentProcessId()
        }

        @inlinable
        package static func getCurrentHandle() -> HANDLE {
            unsafe GetCurrentProcess()
        }

        package static func terminate(handle: HANDLE, exitCode: UInt32) -> Bool {
            unsafe TerminateProcess(handle, exitCode)
        }

        package static func getExitCode(handle: HANDLE) -> UInt32? {
            var exitCode: DWORD = 0
            guard unsafe GetExitCodeProcess(handle, &exitCode) else {
                return nil
            }

            if exitCode == DWORD(STILL_ACTIVE), unsafe WaitForSingleObject(handle, 0) != DWORD(WAIT_OBJECT_0) {
                return nil
            }
            return exitCode
        }

        package static func wait(handle: HANDLE, timeout: DWORD = DWORD(INFINITE)) -> DWORD {
            unsafe WaitForSingleObject(handle, timeout)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process {

        public static func wait(
            _ process: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Error) {
            guard let handle = unsafe UnsafeMutableRawPointer(bitPattern: process._rawValue) else {
                throw .wait(.win32(UInt32(ERROR_INVALID_HANDLE)))
            }
            guard wait(handle: handle) == DWORD(WAIT_OBJECT_0) else {
                throw .wait(.win32(GetLastError()))
            }
        }

    }

    extension Microsoft.Windows.`32`.Kernel.Process.Exit {

        public static func code(
            of process: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.Process.Error) -> UInt32 {
            guard let handle = unsafe UnsafeMutableRawPointer(bitPattern: process._rawValue) else {
                throw .wait(.win32(UInt32(ERROR_INVALID_HANDLE)))
            }
            var exitCode: DWORD = 0
            guard unsafe GetExitCodeProcess(handle, &exitCode) else {
                throw .wait(.win32(GetLastError()))
            }
            return exitCode
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process {

        @safe @frozen public struct Info {

            package let processHandle: HANDLE

            package let threadHandle: HANDLE

            public let processId: UInt32

            public let threadId: UInt32
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Info {

        public func close() {
            _ = unsafe CloseHandle(processHandle)
            _ = unsafe CloseHandle(threadHandle)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func create(
            applicationName: UnsafePointer<UInt16>? = nil,
            commandLine: UnsafeMutablePointer<UInt16>,
            handles: Handles = .withheld,
            creationFlags: UInt32 = 0,
            environment: UnsafeMutableRawPointer? = nil,
            currentDirectory: UnsafePointer<UInt16>? = nil
        ) throws(Error) -> Info {
            var startupInfo = unsafe STARTUPINFOW()
            unsafe startupInfo.cb = unsafe DWORD(MemoryLayout<STARTUPINFOW>.size)

            var processInfo = unsafe PROCESS_INFORMATION()

            let success = unsafe CreateProcessW(
                applicationName,
                commandLine,
                nil,
                nil,
                handles == .inherited,
                creationFlags,
                environment,
                currentDirectory,
                &startupInfo,
                &processInfo
            )

            guard success else {
                throw .create(Error::Error.captureLastError())
            }

            return unsafe Info(
                processHandle: processInfo.hProcess,
                threadHandle: processInfo.hThread,
                processId: processInfo.dwProcessId,
                threadId: processInfo.dwThreadId
            )
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func create(
            commandLine: UnsafeMutablePointer<UInt16>,
            startupInfo: inout STARTUPINFOW,
            handles: Handles = .inherited,
            creationFlags: UInt32 = 0
        ) throws(Error) -> Info {
            var processInfo = unsafe PROCESS_INFORMATION()

            let success = unsafe CreateProcessW(
                nil,
                commandLine,
                nil,
                nil,
                handles == .inherited,
                creationFlags,
                nil,
                nil,
                &startupInfo,
                &processInfo
            )

            guard success else {
                throw .create(Error::Error.captureLastError())
            }

            return unsafe Info(
                processHandle: processInfo.hProcess,
                threadHandle: processInfo.hThread,
                processId: processInfo.dwProcessId,
                threadId: processInfo.dwThreadId
            )
        }
    }

#endif
