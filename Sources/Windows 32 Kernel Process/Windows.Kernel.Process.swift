#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Process {

        @inlinable
        public static func getCurrentId() -> UInt32 {
            GetCurrentProcessId()
        }

        @inlinable
        package static func getCurrentHandle() -> HANDLE {
            GetCurrentProcess()
        }

        package static func terminate(handle: HANDLE, exitCode: UInt32) -> Bool {
            TerminateProcess(handle, exitCode)
        }

        package static func getExitCode(handle: HANDLE) -> UInt32? {
            var exitCode: DWORD = 0
            guard GetExitCodeProcess(handle, &exitCode) else {
                return nil
            }

            if exitCode == DWORD(STILL_ACTIVE), WaitForSingleObject(handle, 0) != DWORD(WAIT_OBJECT_0) {
                return nil
            }
            return exitCode
        }

        package static func wait(handle: HANDLE, timeout: DWORD = DWORD(INFINITE)) -> DWORD {
            WaitForSingleObject(handle, timeout)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process {

        public struct Info {

            package let processHandle: HANDLE

            package let threadHandle: HANDLE

            public let processId: UInt32

            public let threadId: UInt32
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Info {

        public func close() {
            _ = CloseHandle(processHandle)
            _ = CloseHandle(threadHandle)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process {

        public static func create(
            applicationName: UnsafePointer<UInt16>? = nil,
            commandLine: UnsafeMutablePointer<UInt16>,
            handles: Handles = .withheld,
            creationFlags: UInt32 = 0,
            environment: UnsafeMutableRawPointer? = nil,
            currentDirectory: UnsafePointer<UInt16>? = nil
        ) throws(Error) -> Info {
            var startupInfo = STARTUPINFOW()
            startupInfo.cb = DWORD(MemoryLayout<STARTUPINFOW>.size)

            var processInfo = PROCESS_INFORMATION()

            let success = CreateProcessW(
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

            return Info(
                processHandle: processInfo.hProcess,
                threadHandle: processInfo.hThread,
                processId: processInfo.dwProcessId,
                threadId: processInfo.dwThreadId
            )
        }

        public static func create(
            commandLine: UnsafeMutablePointer<UInt16>,
            startupInfo: inout STARTUPINFOW,
            handles: Handles = .inherited,
            creationFlags: UInt32 = 0
        ) throws(Error) -> Info {
            var processInfo = PROCESS_INFORMATION()

            let success = CreateProcessW(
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

            return Info(
                processHandle: processInfo.hProcess,
                threadHandle: processInfo.hThread,
                processId: processInfo.dwProcessId,
                threadId: processInfo.dwThreadId
            )
        }
    }

#endif
