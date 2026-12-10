#if File
    public import Pair

    #if os(Windows)
        internal import WinSDK
    #endif

    extension Microsoft.Windows.`32`.Kernel.Pipe {

        public typealias Descriptors = Tagged<
            Microsoft.Windows.`32`.Kernel.Pipe,
            Pair<Microsoft.Windows.`32`.Kernel.Descriptor, Microsoft.Windows.`32`.Kernel.Descriptor>
        >
    }

    extension Tagged
    where
        Tag == Microsoft.Windows.`32`.Kernel.Pipe,
        Underlying == Pair<Microsoft.Windows.`32`.Kernel.Descriptor, Microsoft.Windows.`32`.Kernel.Descriptor>
    {

        public var read: Microsoft.Windows.`32`.Kernel.Descriptor {
            @inlinable _read { yield underlying.first }
        }

        public var write: Microsoft.Windows.`32`.Kernel.Descriptor {
            @inlinable _read { yield underlying.second }
        }

        @inlinable
        package init(
            read: consuming Microsoft.Windows.`32`.Kernel.Descriptor,
            write: consuming Microsoft.Windows.`32`.Kernel.Descriptor
        ) {
            self.init(_unchecked: Pair(read, write))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe {

        public static func pipe() throws(Error) -> Descriptors {
            #if os(Windows)
                var readHandle: HANDLE? = nil
                var writeHandle: HANDLE? = nil

                var security = unsafe SECURITY_ATTRIBUTES()
                unsafe security.nLength = unsafe DWORD(MemoryLayout<SECURITY_ATTRIBUTES>.size)
                unsafe security.bInheritHandle = true
                unsafe security.lpSecurityDescriptor = nil

                guard unsafe CreatePipe(&readHandle, &writeHandle, &security, 0) else {
                    throw Error.current()
                }

                guard let read = unsafe readHandle, let write = unsafe writeHandle else {
                    throw Error.current()
                }

                return Descriptors(
                    read: Microsoft.Windows.`32`.Kernel.Descriptor(_raw: UInt(bitPattern: read)),
                    write: Microsoft.Windows.`32`.Kernel.Descriptor(_raw: UInt(bitPattern: write))
                )
            #else

                throw Error.platform(Error::Error(code: .win32(0)))
            #endif
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Error {

        @usableFromInline
        internal static func current() -> Self {
            #if os(Windows)
                return Self(code: Error::Error.captureLastError())
            #else
                return .platform(Error::Error(code: .win32(0)))
            #endif
        }
    }
#endif
