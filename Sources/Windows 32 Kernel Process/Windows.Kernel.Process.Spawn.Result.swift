#if File
    extension Windows.`32`.Kernel.Process.Spawn {

        public struct Result: ~Copyable, Sendable {

            public let processHandle: Windows.`32`.Kernel.Descriptor

            public let threadHandle: Windows.`32`.Kernel.Descriptor

            public let processID: UInt32

            public let threadID: UInt32

            @inlinable
            public init(
                processHandle: consuming Windows.`32`.Kernel.Descriptor,
                threadHandle: consuming Windows.`32`.Kernel.Descriptor,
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
