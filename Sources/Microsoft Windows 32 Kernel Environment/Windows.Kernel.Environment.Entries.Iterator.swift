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
                // SAFETY: the block of GetEnvironmentStringsW carries no length; each entry ends at its NUL, before the block's final NUL.
                unsafe end = unsafe end.advanced(by: 1)
            }

            let length = unsafe current.distance(to: end)
            guard length > 0 else {
                return nil
            }

            let chars = unsafe [UInt16](UnsafeBufferPointer(start: current, count: length))

            // SAFETY: `end` is the NUL of this entry; the block's final NUL follows the last entry, so the next character is in the block.
            unsafe current = unsafe end.advanced(by: 1)

            return Microsoft.Windows.`32`.Kernel.Environment.Entries.Entry(raw: chars)
        }
    }

#endif
