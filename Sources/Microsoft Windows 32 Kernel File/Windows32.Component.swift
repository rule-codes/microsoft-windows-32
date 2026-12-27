#if File && os(Windows)

    public import Binary

    extension Microsoft.Windows32 {

        @frozen
        public struct Component: Hashable, Sendable {

            @usableFromInline
            internal var _units: Path.Small<256>

            @inlinable
            internal init(_units units: Path.Small<256>) {
                self._units = units
            }
        }
    }

    extension Microsoft.Windows32.Component {

        public static var separator: Path.Char { 0x5C }

        public static var alternateSeparator: Path.Char { 0x2F }

        public static let reserved: Set<Swift::String> = [
            "CON", "PRN", "AUX", "NUL",
            "COM1", "COM2", "COM3", "COM4", "COM5", "COM6", "COM7", "COM8", "COM9",
            "LPT1", "LPT2", "LPT3", "LPT4", "LPT5", "LPT6", "LPT7", "LPT8", "LPT9",
        ]
    }

    extension Microsoft.Windows32.Component {

        @inlinable
        public init(_ string: Swift::String) throws(Error) {
            guard !string.isEmpty else { throw .empty }
            for byte in string.utf8 {
                switch byte {
                case 0x00: throw .containsInteriorNUL

                case UInt8(ascii: "\\"), UInt8(ascii: "/"): throw .containsPathSeparator

                case UInt8(ascii: ":"), UInt8(ascii: "*"), UInt8(ascii: "?"), UInt8(ascii: "\""),
                    UInt8(ascii: "<"), UInt8(ascii: ">"), UInt8(ascii: "|"):
                    throw .containsReservedCharacter

                default:
                    if byte < 0x20 || byte == 0x7F { throw .containsControlCharacters }
                }
            }
            if string != ".", string != "..", let last = string.last, last == "." || last == " " {
                throw .trailingDotOrSpace
            }
            if Self.reserved.contains(string.prefix { $0 != "." }.uppercased()) { throw .reservedName }
            do throws(Path.Error) {
                self.init(_units: try Path.Small<256>(validating: string))
            } catch {
                switch error {
                case .empty: throw .empty
                case .containsControlCharacters: throw .containsControlCharacters
                case .containsInteriorNUL: throw .containsInteriorNUL
                }
            }
        }

        @inlinable
        public init(platformNative codeUnits: [Path.Char]) throws(Error) {
            guard let string = Swift::String(validating: codeUnits, as: Path.Codec.self) else {
                throw .invalidUTF8
            }
            try self.init(string)
        }

        @inlinable
        public init(unchecked units: Swift::Span<Path.Char>) {
            self.init(_units: Path.Small<256>(units))
        }

        @inlinable
        public init(unchecked string: Swift::String) {
            let units = string.utf16
            unsafe self.init(
                _units: Path.Small<256>(count: Cardinal(UInt(units.count))) { base in
                    var index = 0
                    for unit in units {
                        unsafe base[index] = unit
                        index += 1
                    }
                }
            )
        }
    }

    extension Microsoft.Windows32.Component {

        @inlinable
        public var string: Swift::String { _units.string }

        @inlinable
        public var count: Int { _units.count }

        @inlinable
        public var view: Path.Borrowed {
            @_lifetime(borrow self) borrowing get {
                _units.view
            }
        }
    }

    extension Swift::String {

        @inlinable
        public init(_ component: Microsoft.Windows32.Component) {
            self = component.string
        }
    }

    extension Microsoft.Windows32.Component: CustomStringConvertible, CustomDebugStringConvertible {

        public var description: Swift::String { string }

        public var debugDescription: Swift::String { "Path.Component(\"\(string)\")" }
    }

    extension Microsoft.Windows32.Component: Binary.Serializable {

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ component: borrowing Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            buffer.append(contentsOf: component.string.utf8.map(Byte.init(bitPattern:)))
        }
    }

#endif
