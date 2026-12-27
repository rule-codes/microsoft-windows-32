#if MemoryMap && os(Windows)
    internal import Memory

    extension Memory.Address {

        internal var location: UnsafeMutableRawPointer? {
            unsafe UnsafeMutableRawPointer(bitPattern: bitPattern)
        }
    }

#endif
