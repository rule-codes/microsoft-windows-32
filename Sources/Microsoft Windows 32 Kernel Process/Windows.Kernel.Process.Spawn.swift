#if File
    #if os(Windows)
        internal import WinSDK
        internal import Path
    #endif

    extension Microsoft.Windows.`32`.Kernel.Process {

        @frozen public enum Spawn: Sendable {}
    }

    #if os(Windows)

        extension Microsoft.Windows.`32`.Kernel.Process.Spawn {

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
            public static func spawn(
                executable: UnsafePointer<UInt16>?,
                commandLine: UnsafeMutablePointer<UInt16>,
                environment: UnsafeMutableRawPointer?,
                workingDirectory: UnsafePointer<UInt16>?,
                actions: borrowing Actions
            ) throws(Microsoft.Windows.`32`.Kernel.Process.Error) -> Result {
                try unsafe _spawn(
                    executable: executable,
                    commandLine: commandLine,
                    environment: environment,
                    workingDirectory: workingDirectory,
                    actions: actions,
                    suspended: false,
                    preparation: { _ in }
                )
            }

            @unsafe
            // swift-linter:disable:next unsafe pointer in public signature
            // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
            public static func spawn(
                executable: UnsafePointer<UInt16>?,
                commandLine: UnsafeMutablePointer<UInt16>,
                environment: UnsafeMutableRawPointer?,
                workingDirectory: UnsafePointer<UInt16>?,
                actions: borrowing Actions,
                job: borrowing Microsoft.Windows.`32`.Kernel.Process.Job
            ) throws(Microsoft.Windows.`32`.Kernel.Process.Error) -> Result {
                try unsafe _spawn(
                    executable: executable,
                    commandLine: commandLine,
                    environment: environment,
                    workingDirectory: workingDirectory,
                    actions: actions,
                    suspended: true
                ) { (result: borrowing Result) throws(Microsoft.Windows.`32`.Kernel.Process.Error) in
                    try job.assign(result.processHandle)
                    let thread = unsafe HANDLE(bitPattern: result.threadHandle._raw)
                    guard unsafe ResumeThread(thread) != UInt32.max else {
                        throw .create(.win32(GetLastError()))
                    }
                }
            }

            @unsafe
            private static func _spawn(
                executable: UnsafePointer<WCHAR>?,
                commandLine: UnsafeMutablePointer<WCHAR>,
                environment: UnsafeMutableRawPointer?,
                workingDirectory: UnsafePointer<WCHAR>?,
                actions: borrowing Actions,
                suspended: Bool,
                preparation: (borrowing Result) throws(Microsoft.Windows.`32`.Kernel.Process.Error) -> Void
            ) throws(Microsoft.Windows.`32`.Kernel.Process.Error) -> Result {
                var startupInfo = unsafe STARTUPINFOEXW()
                unsafe startupInfo.StartupInfo.cb = unsafe DWORD(MemoryLayout<STARTUPINFOEXW>.size)

                var standardInheritance = try Actions()
                let inheritsHandles: Bool
                if actions._inheritHandlesCount > 0 {
                    unsafe startupInfo.lpAttributeList = unsafe actions._attributeList
                    inheritsHandles = true
                } else {
                    for unsafe handle in unsafe _inheritableStandardHandles(actions) {
                        try unsafe standardInheritance._appendInheritedHandle(handle)
                    }
                    inheritsHandles = standardInheritance._inheritHandlesCount > 0
                    unsafe startupInfo.lpAttributeList =
                        inheritsHandles ? unsafe standardInheritance._attributeList : nil
                }

                if let handles = unsafe actions._stdioHandles {
                    unsafe startupInfo.StartupInfo.dwFlags |= DWORD(STARTF_USESTDHANDLES)
                    unsafe startupInfo.StartupInfo.hStdInput = handles.stdin
                    unsafe startupInfo.StartupInfo.hStdOutput = handles.stdout
                    unsafe startupInfo.StartupInfo.hStdError = handles.stderr
                }

                var processInfo = unsafe PROCESS_INFORMATION()

                let creationFlags: DWORD = DWORD(
                    CREATE_UNICODE_ENVIRONMENT | EXTENDED_STARTUPINFO_PRESENT
                        | (suspended ? CREATE_SUSPENDED : 0)
                )

                let success = unsafe withUnsafePointer(to: &startupInfo.StartupInfo) {
                    (siPtr: UnsafePointer<STARTUPINFOW>) -> Bool in
                    let mutableSI = unsafe UnsafeMutablePointer(mutating: siPtr)
                    return unsafe CreateProcessW(
                        executable,
                        commandLine,
                        nil,
                        nil,
                        inheritsHandles,
                        creationFlags,
                        environment,
                        workingDirectory,
                        mutableSI,
                        &processInfo
                    )
                }

                guard success else {
                    let error = Error::Error.captureLastError()
                    _ = consume standardInheritance
                    throw .create(error)
                }
                _ = consume standardInheritance

                let result = unsafe Result(
                    processHandle: Microsoft.Windows.`32`.Kernel.Descriptor(
                        _raw: UInt(bitPattern: processInfo.hProcess)
                    ),
                    threadHandle: Microsoft.Windows.`32`.Kernel.Descriptor(
                        _raw: UInt(bitPattern: processInfo.hThread)
                    ),
                    processID: processInfo.dwProcessId,
                    threadID: processInfo.dwThreadId
                )
                do throws(Microsoft.Windows.`32`.Kernel.Process.Error) {
                    try preparation(result)
                } catch {
                    _ = unsafe TerminateProcess(processInfo.hProcess, 1)
                    _ = unsafe WaitForSingleObject(processInfo.hProcess, INFINITE)
                    throw error
                }
                return result
            }

            private static func _inheritableStandardHandles(
                _ actions: borrowing Actions
            ) -> [HANDLE] {
                let candidates: [HANDLE?] =
                    if let handles = unsafe actions._stdioHandles {
                        unsafe [handles.stdin, handles.stdout, handles.stderr]
                    } else {
                        unsafe [
                            GetStdHandle(STD_INPUT_HANDLE),
                            GetStdHandle(STD_OUTPUT_HANDLE),
                            GetStdHandle(STD_ERROR_HANDLE),
                        ]
                    }

                var inheritable: [HANDLE] = unsafe []
                for unsafe candidate in unsafe candidates {
                    guard let handle = unsafe candidate, unsafe handle != INVALID_HANDLE_VALUE else {
                        continue
                    }
                    var flags: DWORD = 0
                    guard
                        unsafe GetHandleInformation(handle, &flags),
                        flags & DWORD(HANDLE_FLAG_INHERIT) != 0,
                        unsafe !inheritable.contains(handle)
                    else { continue }
                    unsafe inheritable.append(handle)
                }
                return unsafe inheritable
            }
        }

    #endif
#endif
