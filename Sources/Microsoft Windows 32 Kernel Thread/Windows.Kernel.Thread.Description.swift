#if Kernel && os(Windows)
    public import WinSDK
    public import Error

    extension Microsoft.Windows32.Kernel.Thread {

        public enum Description: Sendable {}
    }

    extension Microsoft.Windows32.Kernel.Thread.Description {

        @inlinable
        public static func set(
            _ text: Swift.String,
            for handle: Microsoft.Windows32.Kernel.Thread.Handle = Microsoft.Windows32.Kernel.Thread.current()
        ) throws(Microsoft.Windows32.Kernel.Thread.Error) {
            let result = text.withCString(encodedAs: UTF16.self) { wide in
                unsafe SetThreadDescription(handle._handle, wide)
            }
            guard result >= 0 else {
                throw failure(result)
            }
        }

        @inlinable
        public static func get(
            of handle: Microsoft.Windows32.Kernel.Thread.Handle = Microsoft.Windows32.Kernel.Thread.current()
        ) throws(Microsoft.Windows32.Kernel.Thread.Error) -> Swift.String {
            var buffer: PWSTR? = nil
            let result = unsafe GetThreadDescription(handle._handle, &buffer)
            guard result >= 0 else {
                throw failure(result)
            }
            guard let buffer = unsafe buffer else { return "" }
            defer { _ = unsafe LocalFree(buffer) }
            return unsafe Swift.String(decodingCString: buffer, as: UTF16.self)
        }

        @usableFromInline
        static func failure(_ result: HRESULT) -> Microsoft.Windows32.Kernel.Thread.Error {
            let value = UInt32(bitPattern: result)
            guard value & 0xFFFF_0000 == 0x8007_0000 else { return .descriptionResult(result) }
            return .description(Error::Error(code: .win32(value & 0xFFFF)))
        }
    }

#endif
