#if Kernel && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Console {

        public struct InputMode: OptionSet, Sendable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console.InputMode {

        public static let enableLineInput = Self(rawValue: UInt32(ENABLE_LINE_INPUT))

        public static let enableEchoInput = Self(rawValue: UInt32(ENABLE_ECHO_INPUT))

        public static let enableProcessedInput = Self(rawValue: UInt32(ENABLE_PROCESSED_INPUT))

        public static let enableWindowInput = Self(rawValue: UInt32(ENABLE_WINDOW_INPUT))

        public static let enableMouseInput = Self(rawValue: UInt32(ENABLE_MOUSE_INPUT))

        public static let enableInsertMode = Self(rawValue: UInt32(ENABLE_INSERT_MODE))

        public static let enableQuickEditMode = Self(rawValue: UInt32(ENABLE_QUICK_EDIT_MODE))

        public static let enableVirtualTerminalInput = Self(
            rawValue: UInt32(ENABLE_VIRTUAL_TERMINAL_INPUT)
        )

        public static let `default`: Self = [
            .enableLineInput, .enableEchoInput, .enableProcessedInput,
        ]

        public static let raw: Self = []
    }

#endif
