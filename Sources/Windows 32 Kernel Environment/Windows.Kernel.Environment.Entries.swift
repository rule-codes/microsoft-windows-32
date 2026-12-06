#if Environment && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Environment {

        public struct Entries: ~Copyable {
            private let block: LPWCH

            private var current: LPWCH

            public init?() {
                guard let block = GetEnvironmentStringsW() else {
                    return nil
                }
                self.block = block
                self.current = block
            }

            deinit {
                FreeEnvironmentStringsW(block)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Environment.Entries {
        public func makeIterator() -> Iterator {
            Iterator(current: block)
        }

        public mutating func next() -> Entry? {
            var iterator = Iterator(current: current)
            while let entry = iterator.next() {
                current = iterator.position
                if entry.raw.first == 0x003D {
                    continue
                }
                return entry
            }
            current = iterator.position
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
