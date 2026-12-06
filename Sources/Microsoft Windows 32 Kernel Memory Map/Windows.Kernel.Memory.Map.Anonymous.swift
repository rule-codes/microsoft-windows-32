#if MemoryMap && os(Windows)
    public import Error
    public import Memory
    public import WinSDK

    extension Memory.Map.Anonymous {

        public static func map(
            length: Memory.Address.Count,
            protection: Memory.Map.Protection = [.read, .write]
        ) throws(Memory.Map.Error) -> Memory.Map.Region {
            let addr = try Memory.Map.mapAnonymous(
                length: length,
                protection: protection
            )

            return Memory.Map.Region(base: addr, length: length)
        }

        public static func map(
            addr: Memory.Address,
            length: Memory.Address.Count,
            protection: Memory.Map.Protection
        ) throws(Memory.Map.Error) -> Memory.Map.Region {
            let mappedAddr = try Memory.Map.mapAnonymous(
                addr: addr,
                length: length,
                protection: protection
            )

            return Memory.Map.Region(base: mappedAddr, length: length)
        }

        /// Releases anonymous memory that `map` reserved and committed.
        public static func unmap(
            addr: Memory.Address,
            length: Memory.Address.Count
        ) throws(Memory.Map.Error) {
            guard unsafe WinSDK.VirtualFree(UnsafeMutableRawPointer(addr), 0, DWORD(MEM_RELEASE)) else {
                throw .unmap(Error::Error.captureLastError())
            }
        }
    }

#endif
