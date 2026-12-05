#if os(Windows)
    public import WinSDK

    extension Windows.`32`.Kernel.Pipe {

        public struct Named {
            private init() {}
        }
    }

    extension Windows.`32`.Kernel.Pipe.Named {

        public static func create(
            name: UnsafePointer<WCHAR>,
            openMode: OpenMode = .accessDuplex,
            pipeMode: PipeMode = .defaultByte,
            maxInstances: DWORD = DWORD(PIPE_UNLIMITED_INSTANCES),
            outBufferSize: DWORD = 4096,
            inBufferSize: DWORD = 4096,
            defaultTimeout: DWORD = 0
        ) throws(Windows.`32`.Kernel.Pipe.Error) -> Windows.`32`.Kernel.Descriptor {
            let handle = CreateNamedPipeW(
                name,
                // swift-linter:disable:next raw value access
                // REASON: the PIPE_ACCESS_* bits, handed to CreateNamedPipeW, the Win32 call this literal layer mirrors.
                openMode.rawValue,
                // swift-linter:disable:next raw value access
                // REASON: the PIPE_TYPE_* and PIPE_WAIT bits, handed to CreateNamedPipeW, the Win32 call this literal layer mirrors.
                pipeMode.rawValue,
                maxInstances,
                outBufferSize,
                inBufferSize,
                defaultTimeout,
                nil
            )

            guard handle != INVALID_HANDLE_VALUE else {
                throw .current()
            }

            return Windows.`32`.Kernel.Descriptor(_raw: UInt(bitPattern: handle))
        }

        package static func connect(
            _ handle: UInt
        ) throws(Windows.`32`.Kernel.Pipe.Error) -> Bool {
            if ConnectNamedPipe(Windows.`32`.Kernel.Descriptor.handle(from: handle), nil) {
                return true
            }

            let error = GetLastError()
            if error == DWORD(ERROR_PIPE_CONNECTED) {
                return false
            }

            throw .platform(Error::Error(code: .win32(error)))
        }

        package static func disconnect(
            _ handle: UInt
        ) throws(Windows.`32`.Kernel.Pipe.Error) {
            guard DisconnectNamedPipe(Windows.`32`.Kernel.Descriptor.handle(from: handle)) else {
                throw .current()
            }
        }

        public static func connect(
            _ pipe: borrowing Windows.`32`.Kernel.Descriptor
        ) throws(Windows.`32`.Kernel.Pipe.Error) -> Bool {
            try connect(pipe._rawValue)
        }

        public static func disconnect(
            _ pipe: borrowing Windows.`32`.Kernel.Descriptor
        ) throws(Windows.`32`.Kernel.Pipe.Error) {
            try disconnect(pipe._rawValue)
        }
    }

    extension Windows.`32`.Kernel.Pipe.Named {

        public static func open(
            name: UnsafePointer<WCHAR>,
            access: Windows.`32`.Kernel.File.Open.Mode = .readWrite
        ) throws(Windows.`32`.Kernel.Pipe.Error) -> Windows.`32`.Kernel.Descriptor {
            let handle = CreateFileW(
                name,
                access.windowsDesiredAccess,
                0,
                nil,
                DWORD(OPEN_EXISTING),
                0,
                nil
            )

            guard handle != INVALID_HANDLE_VALUE else {
                throw .current()
            }

            return Windows.`32`.Kernel.Descriptor(_raw: UInt(bitPattern: handle))
        }

        public static func wait(
            name: UnsafePointer<WCHAR>,
            timeout: DWORD = DWORD(NMPWAIT_WAIT_FOREVER)
        ) -> Bool {
            WaitNamedPipeW(name, timeout)
        }
    }

    extension Windows.`32`.Kernel.Pipe.Named {

        package static func getInfo(_ handle: UInt) -> (current: DWORD, max: DWORD)? {
            var flags: DWORD = 0
            var outBufferSize: DWORD = 0
            var inBufferSize: DWORD = 0
            var maxInstances: DWORD = 0

            let pipePtr = Windows.`32`.Kernel.Descriptor.handle(from: handle)
            guard GetNamedPipeInfo(pipePtr, &flags, &outBufferSize, &inBufferSize, &maxInstances)
            else {
                return nil
            }

            var state: DWORD = 0
            var curInstances: DWORD = 0
            guard GetNamedPipeHandleStateW(pipePtr, &state, &curInstances, nil, nil, nil, 0) else {
                return (0, maxInstances)
            }

            return (curInstances, maxInstances)
        }

        package static func peek(
            _ handle: UInt,
            into buffer: UnsafeMutableRawBufferPointer? = nil
        ) -> (read: DWORD, available: DWORD, leftInMessage: DWORD)? {
            var bytesRead: DWORD = 0
            var totalAvailable: DWORD = 0
            var leftInMessage: DWORD = 0

            let result = PeekNamedPipe(
                Windows.`32`.Kernel.Descriptor.handle(from: handle),
                buffer?.baseAddress,
                DWORD(buffer?.count ?? 0),
                &bytesRead,
                &totalAvailable,
                &leftInMessage
            )

            guard result else { return nil }
            return (bytesRead, totalAvailable, leftInMessage)
        }

        package static func getInfo(
            _ pipe: borrowing Windows.`32`.Kernel.Descriptor
        ) -> (current: DWORD, max: DWORD)? {
            getInfo(pipe._rawValue)
        }

        public static func peek(
            _ pipe: borrowing Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer? = nil
        ) -> (read: DWORD, available: DWORD, leftInMessage: DWORD)? {
            peek(pipe._rawValue, into: buffer)
        }
    }

#endif
