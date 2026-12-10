#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Seek {

        @discardableResult
        package static func seek(
            _ handle: UInt,
            offset: Int64,
            origin: Origin
        ) throws(Error) -> Int64 {
            var distance: LARGE_INTEGER = LARGE_INTEGER()
            unsafe distance.QuadPart = offset

            var newPosition: LARGE_INTEGER = LARGE_INTEGER()
            let success = unsafe SetFilePointerEx(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                distance,
                &newPosition,
                origin.windowsMoveMethod
            )

            guard success else {
                throw Error.current()
            }

            return unsafe newPosition.QuadPart
        }

        package static func tell(_ handle: UInt) throws(Error) -> Int64 {
            try seek(handle, offset: 0, origin: .current)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek {

        @discardableResult
        public static func seek(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            offset: Int64,
            origin: Origin
        ) throws(Error) -> Int64 {
            guard descriptor.isValid else {
                throw .invalidDescriptor
            }
            return try seek(descriptor._rawValue, offset: offset, origin: origin)
        }

        public static func tell(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Error) -> Int64 {
            guard descriptor.isValid else {
                throw .invalidDescriptor
            }
            return try tell(descriptor._rawValue)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek.Origin {

        @usableFromInline
        package var windowsMoveMethod: DWORD {
            switch self {
            case .start:
                return DWORD(FILE_BEGIN)

            case .current:
                return DWORD(FILE_CURRENT)

            case .end:
                return DWORD(FILE_END)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek {
        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Seek.Error
        public typealias Origin = Microsoft.Windows.`32`.Kernel.File.Seek.Origin
    }

    extension Microsoft.Windows.`32`.Kernel.File.Seek.Error {

        internal static func current() -> Self {
            let code = Error::Error.captureLastError()
            guard let win32Code = code.win32 else {
                return .platform(code: code)
            }

            switch win32Code {
            case UInt32(ERROR_INVALID_HANDLE):
                return .invalidDescriptor

            case UInt32(ERROR_INVALID_PARAMETER):
                return .negativeOffset

            case UInt32(ERROR_BROKEN_PIPE):
                return .notSeekable

            default:
                return .platform(code: code)
            }
        }
    }

#endif
