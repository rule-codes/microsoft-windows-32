#if File
    extension Microsoft.Windows.`32`.Kernel.Process.Spawn {

        public struct Result: ~Copyable, Sendable {

            public let processHandle: Microsoft.Windows.`32`.Kernel.Descriptor

            public let threadHandle: Microsoft.Windows.`32`.Kernel.Descriptor

            public let processID: UInt32

            public let threadID: UInt32

            @inlinable
            public init(
                processHandle: consuming Microsoft.Windows.`32`.Kernel.Descriptor,
                threadHandle: consuming Microsoft.Windows.`32`.Kernel.Descriptor,
                processID: UInt32,
                threadID: UInt32
            ) {
                self.processHandle = processHandle
                self.threadHandle = threadHandle
                self.processID = processID
                self.threadID = threadID
            }
        }
    }
#endif
