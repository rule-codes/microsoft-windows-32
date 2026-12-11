#if Kernel
    extension Microsoft.Windows.`32`.Kernel.File {

        // UNFROZEN: more facts about an open file may join.
        public struct Handle: ~Copyable, Sendable {

            public let descriptor: Microsoft.Windows.`32`.Kernel.File.Descriptor

            public let direct: Microsoft.Windows.`32`.Kernel.File.Direct.Mode.Resolved

            public let requirements: Microsoft.Windows.`32`.Kernel.File.Direct.Requirements

            public init(
                descriptor: consuming Microsoft.Windows.`32`.Kernel.File.Descriptor,
                direct: Microsoft.Windows.`32`.Kernel.File.Direct.Mode.Resolved,
                requirements: Microsoft.Windows.`32`.Kernel.File.Direct.Requirements
            ) {
                self.descriptor = descriptor
                self.direct = direct
                self.requirements = requirements
            }
        }
    }
#endif
