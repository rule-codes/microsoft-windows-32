#if Kernel && os(Windows)
    public import Error
    internal import WinSDK

    extension Error::Error.Code {

        public var win32Message: Swift.String? {
            switch self {
            case .posix:
                return nil

            case .win32(let rawValue):
                let flags: DWORD =
                    DWORD(
                        FORMAT_MESSAGE_ALLOCATE_BUFFER | FORMAT_MESSAGE_FROM_SYSTEM
                            | FORMAT_MESSAGE_IGNORE_INSERTS
                    )

                var buffer: LPWSTR? = nil

                let langNeutralSublangDefault: DWORD = 0x0400

                let length: DWORD = withUnsafeMutablePointer(to: &buffer) { bufferPtr in
                    unsafe bufferPtr.withMemoryRebound(to: WCHAR.self, capacity: 1) { widePtr in
                        unsafe FormatMessageW(
                            flags,
                            nil,
                            rawValue,
                            langNeutralSublangDefault,
                            widePtr,
                            0,
                            nil
                        )
                    }
                }

                guard length > 0, let buffer = unsafe buffer else { return nil }
                defer { _ = unsafe LocalFree(buffer) }

                let u16 = unsafe UnsafeBufferPointer(start: buffer, count: Swift.Int(length))
                var message = unsafe Swift.String(decoding: u16, as: UTF16.self)

                while let last = message.utf8.last,
                    last == UInt8(ascii: "\r") || last == UInt8(ascii: "\n")
                        || last == UInt8(ascii: " ") || last == UInt8(ascii: "\t")
                {
                    message.removeLast()
                }
                return message
            }
        }
    }
#endif
