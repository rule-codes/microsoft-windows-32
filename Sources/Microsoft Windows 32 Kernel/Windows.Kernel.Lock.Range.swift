#if Kernel
    public import Memory_Allocation

    extension Microsoft.Windows.`32`.Kernel.Lock {

        public enum Range: Sendable, Equatable, Hashable {

            case file

            case bytes(start: Microsoft.Windows.`32`.Kernel.File.Offset, end: Microsoft.Windows.`32`.Kernel.File.Offset)

            @inlinable
            public init(
                forMappingAt offset: Microsoft.Windows.`32`.Kernel.File.Offset,
                length: Microsoft.Windows.`32`.Kernel.File.Size,
                granularity: Memory.Allocation.Granularity
            ) {

                let (sum, overflow) = offset.underlying.addingReportingOverflow(length.underlying)
                guard !overflow else {
                    self = .bytes(start: offset, end: .max)
                    return
                }
                let roundedEnd = Microsoft.Windows.`32`.Kernel.File.Offset(granularity.underlying.align(up: sum))
                self = .bytes(start: offset, end: roundedEnd)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Lock.Range {

        @inlinable
        public static func bytes(
            start: Microsoft.Windows.`32`.Kernel.File.Offset,
            length: Microsoft.Windows.`32`.Kernel.File.Size
        ) -> Self {

            let (sum, overflow) = start.underlying.addingReportingOverflow(length.underlying)
            return .bytes(start: start, end: overflow ? .max : Microsoft.Windows.`32`.Kernel.File.Offset(sum))
        }
    }
#endif
