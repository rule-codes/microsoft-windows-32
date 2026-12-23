#if Terminal && os(Windows)
    public import Terminal
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.IO.Write {

        public static func write(
            _ stream: Terminal.Stream,
            from buffer: RawSpan
        ) throws(Error) -> Cardinal {
            guard buffer.byteCount > 0 else {
                return 0
            }
            let stdHandleId: DWORD
            switch stream {
            case .stdin: stdHandleId = STD_INPUT_HANDLE
            case .stdout: stdHandleId = STD_OUTPUT_HANDLE
            case .stderr: stdHandleId = STD_ERROR_HANDLE
            }
            guard let stdHandle = unsafe GetStdHandle(stdHandleId),
                unsafe stdHandle != INVALID_HANDLE_VALUE
            else {
                throw .handle(.invalid)
            }
            let handle = unsafe UInt(bitPattern: stdHandle)
            let count = try buffer.withUnsafeBytes {
                (bytes: UnsafeRawBufferPointer) throws(Error) -> Int in
                unsafe try Self.write(handle, from: bytes)
            }
            return Cardinal(UInt(count))
        }
    }

#endif
