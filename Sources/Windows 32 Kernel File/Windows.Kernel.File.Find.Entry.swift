#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Find {

        public struct Entry: Sendable {

            public let name: Swift.String

            internal let attributes: DWORD
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Find.Entry {

        public var isDirectory: Bool {
            (attributes & DWORD(FILE_ATTRIBUTE_DIRECTORY)) != 0
        }

        public var isReparsePoint: Bool {
            (attributes & DWORD(FILE_ATTRIBUTE_REPARSE_POINT)) != 0
        }
    }

#endif
