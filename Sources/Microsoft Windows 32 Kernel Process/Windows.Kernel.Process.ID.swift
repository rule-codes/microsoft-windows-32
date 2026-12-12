#if File
    #if os(Windows)
        internal import WinSDK
    #endif

    extension Microsoft.Windows.`32`.Kernel.Process {

        public struct ID: RawRepresentable, Sendable, Hashable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }

            public init(_ rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Process.ID: CustomStringConvertible {

        public var description: Swift.String { "\(rawValue)" }
    }

    #if os(Windows)
        extension Microsoft.Windows.`32`.Kernel.Process.ID {

            public static var current: Self {
                Self(Int32(bitPattern: GetCurrentProcessId()))
            }
        }
    #endif
#endif
