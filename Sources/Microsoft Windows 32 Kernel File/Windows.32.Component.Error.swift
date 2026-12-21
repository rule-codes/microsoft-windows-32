#if File && os(Windows)
    extension Microsoft.Windows.`32`.Component {

        public enum Error: Swift::Error, Sendable, Equatable {

            case empty

            case containsPathSeparator

            case containsControlCharacters

            case containsInteriorNUL

            case containsReservedCharacter

            case reservedName

            case trailingDotOrSpace

            case invalidUTF8
        }
    }

    extension Microsoft.Windows.`32`.Component.Error: CustomStringConvertible {

        public var description: Swift::String {
            switch self {
            case .empty: return "Component is empty"
            case .containsPathSeparator: return "Component contains path separator"
            case .containsControlCharacters: return "Component contains control characters"
            case .containsInteriorNUL: return "Component contains interior NUL byte"
            case .containsReservedCharacter: return "Component contains a character Windows reserves"
            case .reservedName: return "Component names a device Windows reserves"
            case .trailingDotOrSpace: return "Component ends in a dot or a space"
            case .invalidUTF8: return "Component contains invalid UTF-16"
            }
        }
    }

#endif
