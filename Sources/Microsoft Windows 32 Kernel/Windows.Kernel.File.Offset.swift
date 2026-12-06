#if Kernel
    public import Space

    extension Microsoft.Windows.`32`.Kernel.File {

        public typealias Offset = Space::Space.Coordinate.X<Space>.Value<Int64>

        public typealias Delta = Space::Space.Displacement.X<Space>.Value<Int64>
    }

    extension Microsoft.Windows.`32`.Kernel.File.Offset {

        public static let max = Self(Int64.max)
    }

    extension Microsoft.Windows.`32`.Kernel.File.Offset {

        @inlinable
        public init(_ value: some BinaryInteger) {
            self.init(Int64(value))
        }
    }
#endif
