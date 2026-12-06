#if Environment && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.Environment.Entries {

        public struct Entry: Sendable {

            public let raw: [UInt16]

            @usableFromInline
            internal let _name: [UInt16]

            @usableFromInline
            internal let _value: [UInt16]

            init(raw: [UInt16]) {
                self.raw = raw
                let bound = raw.firstIndex(of: 0x003D) ?? raw.endIndex
                var name = Array(raw[..<bound])
                name.append(0)
                self._name = name
                var value = bound < raw.endIndex ? Array(raw[raw.index(after: bound)...]) : []
                value.append(0)
                self._value = value
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Environment.Entries.Entry {

        public var string: String? {
            String(decoding: raw, as: UTF16.self)
        }

        public var parsed: (name: String, value: String)? {
            guard let str = string,
                let eqIndex = str.firstIndex(of: "="),
                eqIndex != str.startIndex
            else {
                return nil
            }
            let name = String(str[..<eqIndex])
            let value = String(str[str.index(after: eqIndex)...])
            return (name, value)
        }
    }

#endif
