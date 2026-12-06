#if Kernel
    extension Microsoft.Windows.`32`.Kernel.Descriptor: Swift.Equatable {
        @inlinable
        public static func == (
            lhs: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            rhs: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) -> Bool {
            lhs._raw == rhs._raw
        }
    }
#endif
