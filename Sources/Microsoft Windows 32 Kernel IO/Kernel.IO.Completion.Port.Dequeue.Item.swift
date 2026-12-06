#if IO && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Dequeue {

        @safe
        @frozen
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: immutable after init: every field is a let, and the OVERLAPPED pointer is the address the kernel gave back, which this type does not read or write.
        public struct Item: @unchecked Sendable {

            public let bytes: UInt32

            public let key: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key

            @unsafe
            public let overlapped: UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>?

            public let status: Status

            @unsafe
            @inlinable
            public init(
                bytes: UInt32,
                key: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key,
                overlapped: UnsafeMutablePointer<
                    Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped
                >?,
                status: Status
            ) {
                self.bytes = bytes
                self.key = key
                self.overlapped = unsafe overlapped
                self.status = status
            }
        }
    }

#endif
