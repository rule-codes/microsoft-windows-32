#if File && os(Windows)
    extension Microsoft.Windows.`32` {

        @frozen public struct Components: Sendable {

            public let path: Path

            @inlinable
            public init(_ path: Path) {
                self.path = path
            }
        }
    }

    extension Microsoft.Windows.`32`.Components: Swift.BidirectionalCollection {

        @inlinable
        public var startIndex: Int { path._firstNonSeparator(from: 0) }

        @inlinable
        public var endIndex: Int { path.count }

        @inlinable
        public subscript(position: Int) -> Microsoft.Windows.`32`.Component {
            let end = path._firstSeparator(from: position) ?? endIndex
            return Microsoft.Windows.`32`.Component(unchecked: path.content.extracting(position..<end))
        }

        @inlinable
        public func index(after index: Int) -> Int {
            let end = path._firstSeparator(from: index) ?? endIndex
            return path._firstNonSeparator(from: end)
        }

        @inlinable
        public func index(before index: Int) -> Int {
            let end = path._lastNonSeparator(before: index)
            return path._lastSeparator(before: end).map { $0 + 1 } ?? 0
        }
    }
#endif
