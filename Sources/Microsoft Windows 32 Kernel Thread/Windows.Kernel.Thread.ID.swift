#if Kernel && os(Windows)

    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Thread {

        @frozen public struct ID: Hashable, Sendable, RawRepresentable, CustomStringConvertible {

            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.ID {
        public var description: String { "tid(\(rawValue))" }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.ID {

        public static var current: Self {
            .init(rawValue: UInt32(GetCurrentThreadId()))
        }
    }

#endif
