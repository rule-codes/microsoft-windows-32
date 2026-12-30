#if File
    #if os(Windows)
        internal import CRT
        internal import WinSDK
        internal import Path
    #endif

    extension Microsoft.Windows32.Kernel.Process {

        public enum Spawn: Sendable {}
    }

    #if os(Windows)

        extension Microsoft.Windows32.Kernel.Process.Spawn {

            @unsafe
            public static func spawn(
                executable: UnsafePointer<UInt16>?,
                commandLine: UnsafeMutablePointer<UInt16>,
                environment: UnsafeMutableRawPointer?,
                workingDirectory: UnsafePointer<UInt16>?,
                actions: borrowing Actions
            ) throws(Microsoft.Windows32.Kernel.Process.Error) -> Result {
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
            public static func spawn(
                executable: UnsafePointer<UInt16>?,
                commandLine: UnsafeMutablePointer<UInt16>,
                environment: UnsafeMutableRawPointer?,
                workingDirectory: UnsafePointer<UInt16>?,
                actions: borrowing Actions,
                job: borrowing Microsoft.Windows32.Kernel.Process.Job
            ) throws(Microsoft.Windows32.Kernel.Process.Error) -> Result {
                try unsafe _spawn(
                    executable: executable,
                    commandLine: commandLine,
                    environment: environment,
                    workingDirectory: workingDirectory,
                    actions: actions,
                    suspended: true
                ) { (result: borrowing Result) throws(Microsoft.Windows32.Kernel.Process.Error) in
                    try job.assign(result.processHandle)
                    let thread = unsafe HANDLE(bitPattern: result.threadHandle._raw)
                    guard unsafe ResumeThread(thread) != UInt32.max else {
                        throw .create(.win32(GetLastError()))
                    }
                }
            }

            @unsafe
            public static func spawn(
                executable: UnsafePointer<UInt16>?,
                commandLine: UnsafeMutablePointer<UInt16>,
                environment: UnsafeMutableRawPointer?,
                workingDirectory: UnsafePointer<UInt16>?,
                actions: borrowing Actions,
                options: Options
            ) throws(Microsoft.Windows32.Kernel.Process.Error) -> Result {
                try unsafe _spawn(
                    executable: executable,
                    commandLine: commandLine,
                    environment: environment,
                    workingDirectory: workingDirectory,
                    actions: actions,
                    suspended: options.suspended,
                    options: options,
                    preparation: { _ in }
                )
            }

            @unsafe
            public static func spawn(
                executable: UnsafePointer<UInt16>?,
                commandLine: UnsafeMutablePointer<UInt16>,
                environment: UnsafeMutableRawPointer?,
                workingDirectory: UnsafePointer<UInt16>?,
                actions: borrowing Actions,
                job: borrowing Microsoft.Windows32.Kernel.Process.Job,
                options: Options
            ) throws(Microsoft.Windows32.Kernel.Process.Error) -> Result {
                let resumes = !options.suspended
                return try unsafe _spawn(
                    executable: executable,
                    commandLine: commandLine,
                    environment: environment,
                    workingDirectory: workingDirectory,
                    actions: actions,
                    suspended: true,
                    options: options
                ) { (result: borrowing Result) throws(Microsoft.Windows32.Kernel.Process.Error) in
                    try job.assign(result.processHandle)
                    if resumes {
                        try Microsoft.Windows32.Kernel.Process.resume(result.threadHandle)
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
                options: Options = Options(),
                preparation: (borrowing Result) throws(Microsoft.Windows32.Kernel.Process.Error) -> Void
            ) throws(Microsoft.Windows32.Kernel.Process.Error) -> Result {
                var startupInfo = unsafe STARTUPINFOEXW()
                unsafe startupInfo.StartupInfo.cb = unsafe DWORD(MemoryLayout<STARTUPINFOEXW>.size)

                var standardInheritance = try Actions()
                let inheritsHandles: Bool
                if options.credentials != nil {
                    unsafe startupInfo.StartupInfo.cb = unsafe DWORD(MemoryLayout<STARTUPINFOW>.size)
                    inheritsHandles = false
                } else if actions._inheritHandlesCount > 0 {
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

                var creationFlags: DWORD = DWORD(CREATE_UNICODE_ENVIRONMENT)
                if options.credentials == nil { creationFlags |= DWORD(EXTENDED_STARTUPINFO_PRESENT) }
                if suspended { creationFlags |= DWORD(CREATE_SUSPENDED) }
                if options.newGroup { creationFlags |= DWORD(CREATE_NEW_PROCESS_GROUP) }
                switch options.console {
                case .inherited: break
                case .new: creationFlags |= DWORD(CREATE_NEW_CONSOLE)
                case .windowless: creationFlags |= DWORD(CREATE_NO_WINDOW)
                case .detached: creationFlags |= DWORD(DETACHED_PROCESS)
                }

                if let show = options.window.show {
                    let command: Int32 =
                        switch show {
                        case .hidden: SW_HIDE
                        case .normal: SW_SHOWNORMAL
                        case .minimized: SW_SHOWMINIMIZED
                        case .maximized: SW_SHOWMAXIMIZED
                        case .inactive: SW_SHOWNOACTIVATE
                        }
                    unsafe startupInfo.StartupInfo.dwFlags |= DWORD(STARTF_USESHOWWINDOW)
                    unsafe startupInfo.StartupInfo.wShowWindow = WORD(command)
                }

                var title: [UInt16] = options.window.title.map { Array($0.utf16) + [0] } ?? []

                let success: Bool = title.withUnsafeMutableBufferPointer { titleBuffer in
                    unsafe startupInfo.StartupInfo.lpTitle = titleBuffer.isEmpty ? nil : titleBuffer.baseAddress
                    return unsafe withUnsafeMutablePointer(to: &startupInfo.StartupInfo) { startup in
                        return unsafe Microsoft.Windows32.Verbatim.withPath(optional: executable) { application in
                            if let credentials = options.credentials {
                                return unsafe _logOn(
                                    credentials,
                                    executable: application,
                                    commandLine: commandLine,
                                    flags: creationFlags,
                                    environment: environment,
                                    workingDirectory: workingDirectory,
                                    startup: startup,
                                    process: &processInfo
                                )
                            }
                            return unsafe CreateProcessW(
                                application,
                                commandLine,
                                nil,
                                nil,
                                inheritsHandles,
                                creationFlags,
                                environment,
                                workingDirectory,
                                startup,
                                &processInfo
                            )
                        }
                    }
                }

                guard success else {
                    let error = Error::Error.captureLastError()
                    _ = consume standardInheritance
                    throw .create(error)
                }
                _ = consume standardInheritance

                let result = unsafe Result(
                    processHandle: Microsoft.Windows32.Kernel.Descriptor(
                        _raw: UInt(bitPattern: processInfo.hProcess)
                    ),
                    threadHandle: Microsoft.Windows32.Kernel.Descriptor(
                        _raw: UInt(bitPattern: processInfo.hThread)
                    ),
                    processID: processInfo.dwProcessId,
                    threadID: processInfo.dwThreadId
                )
                do throws(Microsoft.Windows32.Kernel.Process.Error) {
                    try preparation(result)
                } catch {
                    _ = unsafe TerminateProcess(processInfo.hProcess, 1)
                    _ = unsafe WaitForSingleObject(processInfo.hProcess, INFINITE)
                    throw error
                }
                return result
            }

            @unsafe
            private static func _logOn(
                _ credentials: Credentials,
                executable: UnsafePointer<WCHAR>?,
                commandLine: UnsafeMutablePointer<WCHAR>,
                flags: DWORD,
                environment: UnsafeMutableRawPointer?,
                workingDirectory: UnsafePointer<WCHAR>?,
                startup: UnsafeMutablePointer<STARTUPINFOW>,
                process: inout PROCESS_INFORMATION
            ) -> Bool {
                let user: [WCHAR] = Array(credentials.user.utf16) + [0]
                let accounts: [WCHAR] = Array(credentials.accounts.name.utf16) + [0]
                var password: [WCHAR] = credentials.password.units + [0]
                defer {
                    password.withUnsafeMutableBytes { bytes in
                        if let base = bytes.baseAddress {
                            _ = unsafe memset(base, 0, bytes.count)
                        }
                    }
                }
                return user.withUnsafeBufferPointer { user in
                    accounts.withUnsafeBufferPointer { accounts in
                        password.withUnsafeBufferPointer { password in
                            unsafe CreateProcessWithLogonW(
                                user.baseAddress,
                                accounts.baseAddress,
                                password.baseAddress,
                                DWORD(credentials.loadsProfile ? LOGON_WITH_PROFILE : 0),
                                executable,
                                commandLine,
                                flags,
                                environment,
                                workingDirectory,
                                startup,
                                &process
                            )
                        }
                    }
                }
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
