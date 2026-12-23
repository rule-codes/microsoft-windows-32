#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Process.Job {
        public struct Limit: OptionSet, Sendable {
            public let rawValue: UInt32

            public init(rawValue: UInt32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Process.Job.Limit {
        public static var killOnClose: Self {
            Self(rawValue: UInt32(JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE))
        }
    }

    extension Swift.UInt32 {
        init(_ limits: Microsoft.Windows32.Kernel.Process.Job.Limit) {
            self = limits.rawValue
        }
    }
#endif
