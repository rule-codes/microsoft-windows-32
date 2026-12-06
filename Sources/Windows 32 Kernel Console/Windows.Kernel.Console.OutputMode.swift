#if Kernel && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Console {

        public struct OutputMode: OptionSet, Sendable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console.OutputMode {

        public static let enableProcessedOutput = Self(rawValue: UInt32(ENABLE_PROCESSED_OUTPUT))

        public static let enableWrapAtEolOutput = Self(rawValue: UInt32(ENABLE_WRAP_AT_EOL_OUTPUT))

        public static let enableVirtualTerminalProcessing = Self(
            rawValue: UInt32(ENABLE_VIRTUAL_TERMINAL_PROCESSING)
        )

        public static let disableNewlineAutoReturn = Self(
            rawValue: UInt32(DISABLE_NEWLINE_AUTO_RETURN)
        )

        public static let `default`: Self = [.enableProcessedOutput, .enableWrapAtEolOutput]

        public static let ansi: Self = [
            .enableProcessedOutput, .enableWrapAtEolOutput, .enableVirtualTerminalProcessing,
        ]
    }

#endif
