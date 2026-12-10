#if Terminal && os(Windows)
    public import Terminal
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Write {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func write(
            _ stream: Terminal.Stream,
            from buffer: UnsafeRawBufferPointer
        ) throws(Error) -> Cardinal {
            guard unsafe buffer.baseAddress != nil else {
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
            return unsafe Cardinal(UInt(try Self.write(UInt(bitPattern: stdHandle), from: buffer)))
        }
    }

#endif
