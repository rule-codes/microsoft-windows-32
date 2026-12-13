#if Kernel && os(Windows)
    public import WinSDK
    public import Error

    extension Microsoft.Windows.`32`.Kernel.Thread {

        public struct Priority: Sendable, RawRepresentable, Hashable {

            public let rawValue: Int32

            @inlinable
            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Priority {

        public static let idle = Self(rawValue: Int32(THREAD_PRIORITY_IDLE))

        public static let lowest = Self(rawValue: Int32(THREAD_PRIORITY_LOWEST))

        public static let low = Self(rawValue: Int32(THREAD_PRIORITY_BELOW_NORMAL))

        public static let normal = Self(rawValue: Int32(THREAD_PRIORITY_NORMAL))

        public static let high = Self(rawValue: Int32(THREAD_PRIORITY_ABOVE_NORMAL))

        public static let highest = Self(rawValue: Int32(THREAD_PRIORITY_HIGHEST))

        public static let critical = Self(rawValue: Int32(THREAD_PRIORITY_TIME_CRITICAL))
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Priority {

        @inlinable
        public static func set(
            _ priority: Self,
            for handle: Microsoft.Windows.`32`.Kernel.Thread.Handle = Microsoft.Windows.`32`.Kernel.Thread.current()
        ) throws(Microsoft.Windows.`32`.Kernel.Thread.Error) {
            guard unsafe SetThreadPriority(handle._handle, priority.rawValue) else {
                throw .priority(Error::Error(code: .win32(GetLastError())))
            }
        }

        @inlinable
        public static func get(
            of handle: Microsoft.Windows.`32`.Kernel.Thread.Handle = Microsoft.Windows.`32`.Kernel.Thread.current()
        ) throws(Microsoft.Windows.`32`.Kernel.Thread.Error) -> Self {
            let value = unsafe GetThreadPriority(handle._handle)
            guard value != Int32(THREAD_PRIORITY_ERROR_RETURN) else {
                throw .priority(Error::Error(code: .win32(GetLastError())))
            }
            return Self(rawValue: value)
        }
    }

#endif
