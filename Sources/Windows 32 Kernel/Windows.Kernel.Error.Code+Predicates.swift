#if Kernel && os(Windows)

    extension Error::Error.Code {

        @inlinable
        public var isNotFound: Bool {
            self == .ERROR_FILE_NOT_FOUND
                || self == .ERROR_PATH_NOT_FOUND
        }

        @inlinable
        public var isPermissionDenied: Bool {
            self == .ERROR_ACCESS_DENIED
        }

        @inlinable
        public var isAccessDenied: Bool {
            isPermissionDenied
        }

        @inlinable
        public var isReadOnly: Bool {
            self == .ERROR_WRITE_PROTECT
        }

        @inlinable
        public var isNoSpace: Bool {
            self == .ERROR_DISK_FULL
        }

        @inlinable
        public var isNotDirectory: Bool {
            self == .ERROR_DIRECTORY
        }

        @inlinable
        public var isInvalidPath: Bool {
            self == .ERROR_INVALID_NAME
                || self == .ERROR_BAD_PATHNAME
                || self == .ERROR_INVALID_DRIVE
        }

        @inlinable
        public var isNetworkNotFound: Bool {
            self == .ERROR_BAD_NETPATH
                || self == .ERROR_BAD_NET_NAME
        }
    }

#endif
