#if Terminal && os(Windows)
    public import Terminal

    extension Terminal.Stream.Write {

        @discardableResult
        public func callAsFunction(
            _ bytes: some Swift.Sequence<UInt8>
        ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) -> Cardinal {
            let array = ContiguousArray<UInt8>(bytes)
            let written = try array.withUnsafeBufferPointer {
                (
                    buffer: UnsafeBufferPointer<UInt8>
                ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) -> Int in
                let raw = UnsafeRawBufferPointer(buffer)
                return try unsafe write(raw)
            }
            return Cardinal(UInt(written))
        }

        private func write(
            _ raw: UnsafeRawBufferPointer
        ) throws(Microsoft.Windows32.Kernel.IO.Write.Error) -> Int {
            var written = 0
            while written < raw.count {
                let remaining = unsafe UnsafeRawBufferPointer(rebasing: raw[written..<raw.count])
                let n = try Microsoft.Windows32.Kernel.IO.Write.write(
                    stream,
                    from: unsafe RawSpan(_unsafeBytes: remaining)
                )
                written += Int(clamping: n)
            }
            return written
        }
    }

#endif
