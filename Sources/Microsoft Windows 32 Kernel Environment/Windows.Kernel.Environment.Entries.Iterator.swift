#if Environment && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Environment.Entries {

        public struct Iterator: IteratorProtocol {
            private var current: LPWCH

            init(current: LPWCH) {
                self.current = current
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Environment.Entries.Iterator {

        internal var position: LPWCH { current }

        public mutating func next() -> Microsoft.Windows.`32`.Kernel.Environment.Entries.Entry? {

            guard current.pointee != 0 else {
                return nil
            }

            var end = current
            while end.pointee != 0 {
                end = end.advanced(by: 1)
            }

            let length = current.distance(to: end)
            guard length > 0 else {
                return nil
            }

            var chars = [UInt16](repeating: 0, count: length)
            for i in (0..<length) {
                chars[i] = current.advanced(by: i).pointee
            }

            current = end.advanced(by: 1)

            return Microsoft.Windows.`32`.Kernel.Environment.Entries.Entry(raw: chars)
        }
    }

#endif
