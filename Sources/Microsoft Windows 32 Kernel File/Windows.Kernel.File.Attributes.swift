#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File {

        @frozen public struct Attributes: OptionSet, Sendable {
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
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func setAttributes(
            path: UnsafePointer<UInt16>,
            attributes: Attributes
        ) -> Bool {
            unsafe WinSDK.SetFileAttributesW(path, attributes.rawValue)
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func setAttributes(
            path: UnsafePointer<UInt16>,
            to attributes: Attributes
        ) throws(Microsoft.Windows.`32`.Kernel.File.Attributes.Error) {
            guard unsafe WinSDK.SetFileAttributesW(path, attributes.rawValue) else {
                throw .platform(
                    Error::Error(code: Error::Error.captureLastError())
                )
            }
        }

        @discardableResult
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func insertAttributes(
            path: UnsafePointer<UInt16>,
            _ attributes: Attributes
        ) -> Bool {
            guard var current = unsafe getAttributes(path: path) else {
                return false
            }
            current.insert(attributes)
            return unsafe WinSDK.SetFileAttributesW(path, current.rawValue)
        }

        @discardableResult
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func removeAttributes(
            path: UnsafePointer<UInt16>,
            _ attributes: Attributes
        ) -> Bool {
            guard var current = unsafe getAttributes(path: path) else {
                return false
            }
            current.subtract(attributes)
            return unsafe WinSDK.SetFileAttributesW(path, current.rawValue)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func getAttributes(
            path: UnsafePointer<UInt16>
        ) -> Attributes? {
            let result = unsafe GetFileAttributesW(path)
            guard result != INVALID_FILE_ATTRIBUTES else {
                return nil
            }
            return Attributes(rawValue: result)
        }
    }

#endif
