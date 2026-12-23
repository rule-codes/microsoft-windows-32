#if Terminal && os(Windows)
    public import Terminal

    extension Microsoft.Windows32.Kernel.IO.Write {

        public static func write(
            _ stream: Terminal.Stream,
            from buffer: RawSpan
        ) throws(Error) -> Cardinal {
            guard buffer.byteCount > 0 else {
                return 0
            }
            guard let stdHandle = unsafe stream.handle else {
                throw .handle(.invalid)
            }
            let handle = UInt(bitPattern: stdHandle)
            let count = try buffer.withUnsafeBytes {
                (bytes: UnsafeRawBufferPointer) throws(Error) -> Int in
                unsafe try Self.write(handle, from: bytes)
            }
            return Cardinal(UInt(count))
        }
    }

#endif
