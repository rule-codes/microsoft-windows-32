#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Pipe.Named {

        public struct PipeMode: OptionSet, Sendable {
            public let rawValue: DWORD

            public init(rawValue: DWORD) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Pipe.Named.PipeMode {

        public static let typeByte = Self(rawValue: DWORD(PIPE_TYPE_BYTE))

        public static let typeMessage = Self(rawValue: DWORD(PIPE_TYPE_MESSAGE))

        public static let readModeByte = Self(rawValue: DWORD(PIPE_READMODE_BYTE))

        public static let readModeMessage = Self(rawValue: DWORD(PIPE_READMODE_MESSAGE))

        public static let wait = Self(rawValue: DWORD(PIPE_WAIT))

        public static let noWait = Self(rawValue: DWORD(PIPE_NOWAIT))

        public static let acceptRemoteClients = Self(rawValue: DWORD(PIPE_ACCEPT_REMOTE_CLIENTS))

        public static let rejectRemoteClients = Self(rawValue: DWORD(PIPE_REJECT_REMOTE_CLIENTS))

        public static let defaultByte: Self = [.typeByte, .readModeByte, .wait]

        public static let defaultMessage: Self = [.typeMessage, .readModeMessage, .wait]
    }

#endif
