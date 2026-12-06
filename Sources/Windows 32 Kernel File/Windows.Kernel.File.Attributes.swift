#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File {

        public struct Attributes: OptionSet, Sendable {
            public let rawValue: DWORD

            public init(rawValue: DWORD) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Attributes {

        public static let readOnly = Self(rawValue: DWORD(FILE_ATTRIBUTE_READONLY))

        public static let hidden = Self(rawValue: DWORD(FILE_ATTRIBUTE_HIDDEN))

        public static let system = Self(rawValue: DWORD(FILE_ATTRIBUTE_SYSTEM))

        public static let directory = Self(rawValue: DWORD(FILE_ATTRIBUTE_DIRECTORY))

        public static let archive = Self(rawValue: DWORD(FILE_ATTRIBUTE_ARCHIVE))

        public static let device = Self(rawValue: DWORD(FILE_ATTRIBUTE_DEVICE))

        public static let normal = Self(rawValue: DWORD(FILE_ATTRIBUTE_NORMAL))

        public static let temporary = Self(rawValue: DWORD(FILE_ATTRIBUTE_TEMPORARY))

        public static let sparseFile = Self(rawValue: DWORD(FILE_ATTRIBUTE_SPARSE_FILE))

        public static let reparsePoint = Self(rawValue: DWORD(FILE_ATTRIBUTE_REPARSE_POINT))

        public static let compressed = Self(rawValue: DWORD(FILE_ATTRIBUTE_COMPRESSED))

        public static let offline = Self(rawValue: DWORD(FILE_ATTRIBUTE_OFFLINE))

        public static let notContentIndexed = Self(
            rawValue: DWORD(FILE_ATTRIBUTE_NOT_CONTENT_INDEXED)
        )

        public static let encrypted = Self(rawValue: DWORD(FILE_ATTRIBUTE_ENCRYPTED))
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        @inlinable
        @discardableResult
        public static func setAttributes(
            path: UnsafePointer<UInt16>,
            attributes: Attributes
        ) -> Bool {
            WinSDK.SetFileAttributesW(path, attributes.rawValue)
        }

        public static func setAttributes(
            path: UnsafePointer<UInt16>,
            to attributes: Attributes
        ) throws(Microsoft.Windows.`32`.Kernel.File.Attributes.Error) {
            guard WinSDK.SetFileAttributesW(path, attributes.rawValue) else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
        }

        public static func setReadOnly(
            path: UnsafePointer<UInt16>,
            _ readOnly: Bool
        ) -> Bool {
            let current = GetFileAttributesW(path)
            guard current != INVALID_FILE_ATTRIBUTES else {
                return false
            }

            var newAttributes = current
            if readOnly {
                newAttributes |= DWORD(FILE_ATTRIBUTE_READONLY)
            } else {
                newAttributes &= ~DWORD(FILE_ATTRIBUTE_READONLY)
            }

            return WinSDK.SetFileAttributesW(path, newAttributes)
        }

        public static func setHidden(
            path: UnsafePointer<UInt16>,
            _ hidden: Bool
        ) -> Bool {
            let current = GetFileAttributesW(path)
            guard current != INVALID_FILE_ATTRIBUTES else {
                return false
            }

            var newAttributes = current
            if hidden {
                newAttributes |= DWORD(FILE_ATTRIBUTE_HIDDEN)
            } else {
                newAttributes &= ~DWORD(FILE_ATTRIBUTE_HIDDEN)
            }

            return WinSDK.SetFileAttributesW(path, newAttributes)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        public static func getAttributes(
            path: UnsafePointer<UInt16>
        ) -> Attributes? {
            let result = GetFileAttributesW(path)
            guard result != INVALID_FILE_ATTRIBUTES else {
                return nil
            }
            return Attributes(rawValue: result)
        }
    }

#endif
