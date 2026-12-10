#if MemoryMap && os(Windows)
    internal import Error
    public import Memory
    internal import WinSDK

    extension Memory.Map {

        public static func sync(
            _ address: Memory.Address,
            length: Memory.Address.Count
        ) throws(Memory.Map.Error) {
            guard unsafe FlushViewOfFile(address.pointer, SIZE_T(Int(clamping: length.underlying))) else {
                throw .sync(Error::Error.captureLastError())
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func sync(
            _ buffer: UnsafeRawBufferPointer
        ) throws(Memory.Map.Error) {
            guard let baseAddress = buffer.baseAddress else { return }
            guard unsafe FlushViewOfFile(baseAddress, SIZE_T(buffer.count)) else {
                throw .sync(Error::Error.captureLastError())
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func sync(
            _ buffer: UnsafeMutableRawBufferPointer
        ) throws(Memory.Map.Error) {
            guard let baseAddress = buffer.baseAddress else { return }
            guard unsafe FlushViewOfFile(baseAddress, SIZE_T(buffer.count)) else {
                throw .sync(Error::Error.captureLastError())
            }
        }
    }

#endif
