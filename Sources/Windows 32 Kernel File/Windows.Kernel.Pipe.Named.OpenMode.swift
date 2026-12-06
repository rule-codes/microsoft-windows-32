#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Pipe.Named {

        public struct OpenMode: OptionSet, Sendable {
            public let rawValue: DWORD

            public init(rawValue: DWORD) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Named.OpenMode {

        public static let accessDuplex = Self(rawValue: DWORD(PIPE_ACCESS_DUPLEX))

        public static let accessInbound = Self(rawValue: DWORD(PIPE_ACCESS_INBOUND))

        public static let accessOutbound = Self(rawValue: DWORD(PIPE_ACCESS_OUTBOUND))

        public static let overlapped = Self(rawValue: DWORD(FILE_FLAG_OVERLAPPED))

        public static let writeThrough = Self(rawValue: DWORD(FILE_FLAG_WRITE_THROUGH))

        public static let firstPipeInstance = Self(rawValue: DWORD(FILE_FLAG_FIRST_PIPE_INSTANCE))
    }

#endif
