#if Environment && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Environment.Entries {

        // UNFROZEN: its field is the state of a walk over the block, not its meaning.
        @safe public struct Iterator: IteratorProtocol {
            private var current: LPWCH

            init(current: LPWCH) {
                unsafe self.current = unsafe current
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Environment.Entries.Iterator {

        internal var position: LPWCH { unsafe current }

        public mutating func next() -> Microsoft.Windows.`32`.Kernel.Environment.Entries.Entry? {

            guard unsafe current.pointee != 0 else {
                return nil
            }

            var end = unsafe current
            while unsafe end.pointee != 0 {
                unsafe end = unsafe end.advanced(by: 1)
            }

            let length = unsafe current.distance(to: end)
            guard length > 0 else {
                return nil
            }

            var chars = [UInt16](repeating: 0, count: length)
            for i in (0..<length) {
                chars[i] = unsafe current.advanced(by: i).pointee
            }

            unsafe current = unsafe end.advanced(by: 1)

            return Microsoft.Windows.`32`.Kernel.Environment.Entries.Entry(raw: chars)
        }
    }

#endif
