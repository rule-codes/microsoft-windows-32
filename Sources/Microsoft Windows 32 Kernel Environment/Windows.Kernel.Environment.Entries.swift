#if Environment && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Environment {

        // UNFROZEN: its fields are the state of a walk over the block, not its meaning.
        @safe public struct Entries: ~Copyable {
            private let block: LPWCH

            private var current: LPWCH

            public init?() {
                guard let block = unsafe GetEnvironmentStringsW() else {
                    return nil
                }
                unsafe self.block = unsafe block
                unsafe self.current = unsafe block
            }

            deinit {
                unsafe FreeEnvironmentStringsW(block)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Environment.Entries {
        public func makeIterator() -> Iterator {
            unsafe Iterator(current: block)
        }

        public mutating func next() -> Entry? {
            var iterator = unsafe Iterator(current: current)
            while let entry = iterator.next() {
                unsafe current = unsafe iterator.position
                if entry.raw.first == 0x003D {
                    continue
                }
                return entry
            }
            unsafe current = unsafe iterator.position
            return nil
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Environment {

        public static func all() -> [String: String]? {
            guard let entries = Entries() else { return nil }

            var result = [String: String]()
            var iterator = entries.makeIterator()
            while let entry = iterator.next() {
                if let (name, value) = entry.parsed {
                    result[name] = value
                }
            }
            return result
        }
    }

#endif
