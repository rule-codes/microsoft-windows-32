#if Kernel
    public import Space

    extension Microsoft.Windows32.Kernel.File {

        public typealias Offset = Space::Space.Coordinate.X<Space>.Value<Int64>

        public typealias Delta = Space::Space.Displacement.X<Space>.Value<Int64>
    }

    extension Microsoft.Windows32.Kernel.File.Offset {

        public static let max = Self(Int64.max)
    }

    extension Microsoft.Windows32.Kernel.File.Offset {

        @inlinable
        public init(_ value: Int) {
            self.init(Int64(value))
        }

        @inlinable
        public init?(exactly value: some BinaryInteger) {
            guard let value = Int64(exactly: value) else { return nil }
            self.init(value)
        }
    }
#endif
