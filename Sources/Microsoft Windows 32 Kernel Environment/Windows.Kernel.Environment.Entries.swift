#if Environment && os(Windows)
    public import WinSDK

    extension Microsoft.Windows32.Kernel.Environment {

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

    extension Microsoft.Windows32.Kernel.Environment.Entries {
        public mutating func next() -> Entry? {
            while unsafe current.pointee != 0 {
                var end = unsafe current
                while unsafe end.pointee != 0 {
                    // SAFETY: the block of GetEnvironmentStringsW carries no length; each entry ends at its NUL, before the block's final NUL.
                    unsafe end += 1
                }
                let entry = unsafe Entry(raw: Array(UnsafeBufferPointer(start: current, count: current.distance(to: end))))
                // SAFETY: `end` is the NUL of this entry; the block's final NUL follows the last entry, so the next character is in the block.
                unsafe current = unsafe end + 1
                if entry.raw.first != 0x003D {
                    return entry
                }
            }
            return nil
        }
    }

    extension Microsoft.Windows32.Kernel.Environment {

        public static func all() -> [String: String]? {
            guard var entries = Entries() else { return nil }

            var result = [String: String]()
            while let entry = entries.next() {
                if let (name, value) = entry.parsed {
                    result[name] = value
                }
            }
            return result
        }
    }

#endif
