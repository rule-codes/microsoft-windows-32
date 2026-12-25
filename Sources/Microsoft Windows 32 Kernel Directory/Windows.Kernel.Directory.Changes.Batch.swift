#if Directory && os(Windows)
    extension Microsoft.Windows32.Kernel.Directory.Changes {

        public enum Batch: Equatable {

            case records([Record])

            case overflow
        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Changes.Batch {

        public init(
            decoding bytes: [UInt8]
        ) throws(Microsoft.Windows32.Kernel.Directory.Changes.Error) {
            guard !bytes.isEmpty else {
                self = .overflow
                return
            }
            var records: [Microsoft.Windows32.Kernel.Directory.Changes.Record] = []
            var start = 0
            while true {
                guard start + 12 <= bytes.count else { throw .malformed }
                let next = Int(Self.integer(bytes, at: start))
                let action = Self.integer(bytes, at: start + 4)
                let length = Int(Self.integer(bytes, at: start + 8))
                let first = start + 12
                guard length % 2 == 0, length <= bytes.count - first else { throw .malformed }
                var name: [UInt16] = []
                name.reserveCapacity(length / 2)
                for index in stride(from: first, to: first + length, by: 2) {
                    name.append(UInt16(bytes[index]) | UInt16(bytes[index + 1]) << 8)
                }
                records.append(.init(action: .init(rawValue: action), name: name))
                guard next != 0 else { break }
                guard next >= 12, next <= bytes.count - start else { throw .malformed }
                start += next
            }
            self = .records(records)
        }

        private static func integer(_ bytes: [UInt8], at index: Int) -> UInt32 {
            UInt32(bytes[index])
                | UInt32(bytes[index + 1]) << 8
                | UInt32(bytes[index + 2]) << 16
                | UInt32(bytes[index + 3]) << 24
        }
    }
#endif
