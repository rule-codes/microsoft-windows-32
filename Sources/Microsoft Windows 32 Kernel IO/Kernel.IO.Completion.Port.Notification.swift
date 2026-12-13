#if IO && os(Windows)
    public import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @frozen public struct Notification: OptionSet, Sendable, Hashable {
            public let rawValue: UInt8

            @inlinable
            public init(rawValue: UInt8) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Notification {

        public static let skipPortOnSuccess = Self(rawValue: 0x1)

        public static let skipEventOnHandle = Self(rawValue: 0x2)
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @inlinable
        package static func notify(
            _ handle: UInt,
            skip modes: Notification
        ) throws(Error) {
            let success = unsafe WinSDK.SetFileCompletionNotificationModes(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                UCHAR(modes.rawValue)
            )
            guard success else {
                throw .notification(Error::Error.captureLastError())
            }
        }

        @inlinable
        public static func notify(
            _ handle: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            skip modes: Notification
        ) throws(Error) {
            try notify(handle._rawValue, skip: modes)
        }
    }

#endif
