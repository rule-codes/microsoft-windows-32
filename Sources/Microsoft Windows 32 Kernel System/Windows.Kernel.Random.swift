#if System && os(Windows)
    public import Standard_Library_Extensions_Span
    internal import WinSDK
    public import Random

    extension Microsoft.Windows32.Kernel.Random {

        public static func bCryptGenRandom(
            _ buffer: inout MutableRawSpan
        ) throws(Random.Error) {
            try buffer.withUnsafeMutableBytes {
                (bytes: UnsafeMutableRawBufferPointer) throws(Random.Error) in
                unsafe try fill(bytes)
            }
        }

        private static func fill(
            _ buffer: UnsafeMutableRawBufferPointer
        ) throws(Random.Error) {
            guard let baseAddress = buffer.baseAddress else { return }

            var filled = 0
            while filled < buffer.count {
                let step = ULONG(clamping: buffer.count - filled)
                let status = unsafe BCryptGenRandom(
                    nil,
                    (baseAddress + filled).assumingMemoryBound(to: UInt8.self),
                    step,
                    ULONG(BCRYPT_USE_SYSTEM_PREFERRED_RNG)
                )

                if status != 0 {
                    throw .systemError(status)
                }
                filled += Int(step)
            }
        }

        @inlinable
        public static func bCryptGenRandom(
            _ span: inout Span<UInt8>.Mutable
        ) throws(Random.Error) {
            var bytes = span.mutableBytes
            try bCryptGenRandom(&bytes)
        }

        public static func uint64() -> UInt64? {
            var value: UInt64 = 0
            do {
                try withUnsafeMutableBytes(of: &value) { buffer throws(Random.Error) in
                    unsafe try fill(buffer)
                }
                return value
            } catch {
                return nil
            }
        }

        public static func uint32() -> UInt32? {
            var value: UInt32 = 0
            do {
                try withUnsafeMutableBytes(of: &value) { buffer throws(Random.Error) in
                    unsafe try fill(buffer)
                }
                return value
            } catch {
                return nil
            }
        }
    }
#endif
