#if MemoryMap && os(Windows)
    internal import Error
    public import Memory

    extension Memory.Map {

        public static func advise(
            addr: Memory.Address,
            length: Memory.Address.Count,
            advice: Memory.Map.Advice
        ) {

        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func advise(
            addr: UnsafeMutableRawPointer,
            length: Memory.Address.Count,
            advice: Memory.Map.Advice
        ) {

        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func advise(
            addr: UnsafeRawPointer,
            length: Memory.Address.Count,
            advice: Memory.Map.Advice
        ) {

        }
    }

#endif
