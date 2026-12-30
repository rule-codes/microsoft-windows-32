#if Loader && os(Windows)
    public import Loader
    public import Path
    internal import String
    package import WinSDK

    extension Microsoft.Windows32.Loader.Library {

        @unsafe
        public static func open(path: borrowing Path) throws(Loader.Error) -> Loader.Library.Handle {
            let handle = unsafe path.view.withUnsafePointer { pointer in
                unsafe Microsoft.Windows32.Verbatim.withPath(
                    searched: UnsafeRawPointer(pointer).assumingMemoryBound(to: WCHAR.self)
                ) { unsafe LoadLibraryW($0) }
            }

            guard let handle = unsafe handle else {
                throw .open(captureLastErrorMessage())
            }

            return unsafe Loader.Library.Handle(rawValue: handle)
        }

        @unsafe
        package static func open(
            path: borrowing Path,
            flags: DWORD
        ) throws(Loader.Error) -> Loader.Library.Handle {
            let handle = unsafe path.view.withUnsafePointer { pointer in
                unsafe Microsoft.Windows32.Verbatim.withPath(
                    searched: UnsafeRawPointer(pointer).assumingMemoryBound(to: WCHAR.self)
                ) { unsafe LoadLibraryExW($0, nil, flags) }
            }

            guard let handle = unsafe handle else {
                throw .open(captureLastErrorMessage())
            }

            return unsafe Loader.Library.Handle(rawValue: handle)
        }

        @unsafe
        public static func close(_ handle: Loader.Library.Handle) throws(Loader.Error) {
            let success = unsafe WinSDK.FreeLibrary(
                handle.address.assumingMemoryBound(to: HINSTANCE__.self)
            )
            guard success else {
                throw .close(captureLastErrorMessage())
            }
        }

        @unsafe
        public static func getHandle(moduleName: Swift.String?) -> Loader.Library.Handle? {
            let handle: HMODULE? =
                if let moduleName {
                    moduleName.withCString(encodedAs: UTF16.self) { namePtr in
                        unsafe GetModuleHandleW(namePtr)
                    }
                } else {
                    unsafe GetModuleHandleW(nil)
                }

            guard let handle = unsafe handle else {
                return nil
            }

            return unsafe Loader.Library.Handle(rawValue: handle)
        }
    }

    extension Microsoft.Windows32.Loader.Library {

        @frozen public struct Options: OptionSet, Sendable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows32.Loader.Library.Options {

        public static let dontResolveDllReferences = Self(
            rawValue: UInt32(DONT_RESOLVE_DLL_REFERENCES)
        )

        public static let loadIgnoreCodeAuthzLevel = Self(
            rawValue: UInt32(LOAD_IGNORE_CODE_AUTHZ_LEVEL)
        )

        public static let loadLibraryAsDatafile = Self(rawValue: UInt32(LOAD_LIBRARY_AS_DATAFILE))

        public static let loadLibraryAsDatafileExclusive = Self(
            rawValue: UInt32(LOAD_LIBRARY_AS_DATAFILE_EXCLUSIVE)
        )

        public static let loadLibraryAsImageResource = Self(
            rawValue: UInt32(LOAD_LIBRARY_AS_IMAGE_RESOURCE)
        )

        public static let loadWithAlteredSearchPath = Self(
            rawValue: UInt32(LOAD_WITH_ALTERED_SEARCH_PATH)
        )
    }

#endif
