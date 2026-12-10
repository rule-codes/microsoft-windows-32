#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Pipe {

        @frozen public struct Named {
            private init() {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Named {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func create(
            name: UnsafePointer<UInt16>,
            openMode: OpenMode = .accessDuplex,
            pipeMode: PipeMode = .defaultByte,
            maxInstances: UInt32 = UInt32(PIPE_UNLIMITED_INSTANCES),
            outBufferSize: UInt32 = 4096,
            inBufferSize: UInt32 = 4096,
            defaultTimeout: UInt32 = 0
        ) throws(Microsoft.Windows.`32`.Kernel.Pipe.Error) -> Microsoft.Windows.`32`.Kernel.Descriptor {
            let handle = unsafe WinSDK.CreateNamedPipeW(
                name,
                openMode.rawValue,
                pipeMode.rawValue,
                maxInstances,
                outBufferSize,
                inBufferSize,
                defaultTimeout,
                nil
            )

            guard unsafe handle != INVALID_HANDLE_VALUE else {
                throw .current()
            }

            return Microsoft.Windows.`32`.Kernel.Descriptor(_raw: UInt(bitPattern: handle))
        }

        package static func connect(
            _ handle: UInt
        ) throws(Microsoft.Windows.`32`.Kernel.Pipe.Error) -> Bool {
            if unsafe ConnectNamedPipe(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle), nil) {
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
        ) throws(Microsoft.Windows.`32`.Kernel.Pipe.Error) {
            guard unsafe DisconnectNamedPipe(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle)) else {
                throw .current()
            }
        }

        public static func connect(
            _ pipe: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.Pipe.Error) -> Bool {
            try connect(pipe._rawValue)
        }

        public static func disconnect(
            _ pipe: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.Pipe.Error) {
            try disconnect(pipe._rawValue)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Named {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func open(
            name: UnsafePointer<UInt16>,
            access: Microsoft.Windows.`32`.Kernel.File.Open.Mode = .readWrite
        ) throws(Microsoft.Windows.`32`.Kernel.Pipe.Error) -> Microsoft.Windows.`32`.Kernel.Descriptor {
            let handle = unsafe CreateFileW(
                name,
                access.windowsDesiredAccess,
                0,
                nil,
                DWORD(OPEN_EXISTING),
                0,
                nil
            )

            guard unsafe handle != INVALID_HANDLE_VALUE else {
                throw .current()
            }

            return Microsoft.Windows.`32`.Kernel.Descriptor(_raw: UInt(bitPattern: handle))
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func wait(
            name: UnsafePointer<UInt16>,
            timeout: UInt32 = UInt32(NMPWAIT_WAIT_FOREVER)
        ) -> Bool {
            unsafe WaitNamedPipeW(name, timeout)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Named {

        package static func getInfo(_ handle: UInt) -> (current: DWORD, max: DWORD)? {
            var flags: DWORD = 0
            var outBufferSize: DWORD = 0
            var inBufferSize: DWORD = 0
            var maxInstances: DWORD = 0

            let pipePtr = unsafe Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle)
            guard unsafe GetNamedPipeInfo(pipePtr, &flags, &outBufferSize, &inBufferSize, &maxInstances)
            else {
                return nil
            }

            var state: DWORD = 0
            var curInstances: DWORD = 0
            guard unsafe GetNamedPipeHandleStateW(pipePtr, &state, &curInstances, nil, nil, nil, 0) else {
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

            let result = unsafe PeekNamedPipe(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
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
            _ pipe: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) -> (current: DWORD, max: DWORD)? {
            getInfo(pipe._rawValue)
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func peek(
            _ pipe: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            into buffer: UnsafeMutableRawBufferPointer? = nil
        ) -> (read: UInt32, available: UInt32, leftInMessage: UInt32)? {
            unsafe peek(pipe._rawValue, into: buffer)
        }
    }

#endif
