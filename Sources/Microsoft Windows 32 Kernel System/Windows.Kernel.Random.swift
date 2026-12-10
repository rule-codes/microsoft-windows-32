#if System && os(Windows)
    public import Standard_Library_Extensions_Span
    internal import WinSDK
    public import Random

    extension Microsoft.Windows.`32`.Kernel.Random {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func bCryptGenRandom(
            _ buffer: UnsafeMutableRawBufferPointer
        ) throws(Random.Error) {
            guard let baseAddress = buffer.baseAddress, buffer.count > 0 else { return }

            let status = unsafe BCryptGenRandom(
                nil,
                baseAddress.assumingMemoryBound(to: UInt8.self),
                ULONG(buffer.count),
                ULONG(BCRYPT_USE_SYSTEM_PREFERRED_RNG)
            )

            if status != 0 {
                throw .systemError(status)
            }
        }

        @inlinable
        public static func bCryptGenRandom(
            _ span: inout Span<UInt8>.Mutable
        ) throws(Random.Error) {
            try span.withUnsafeMutableBytes { buffer throws(Random.Error) in
                unsafe try bCryptGenRandom(buffer)
            }
        }

        public static func uint64() -> UInt64? {
            var value: UInt64 = 0
            do {
                try withUnsafeMutableBytes(of: &value) { buffer throws(Random.Error) in
                    unsafe try bCryptGenRandom(buffer)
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
                    unsafe try bCryptGenRandom(buffer)
                }
                return value
            } catch {
                return nil
            }
        }
    }
#endif
