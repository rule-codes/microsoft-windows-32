#if Terminal && os(Windows)
    public import Terminal

    extension Terminal.Stream.Write {

        @discardableResult
        public func callAsFunction(
            _ bytes: some Swift.Sequence<UInt8>
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) -> Cardinal {
            let array = ContiguousArray<UInt8>(bytes)
            let written = try unsafe array.withUnsafeBufferPointer {
                (
                    buffer: UnsafeBufferPointer<UInt8>
                ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) -> Int in
                let raw = UnsafeRawBufferPointer(buffer)
                return try unsafe write(raw)
            }
            return Cardinal(UInt(written))
        }

        private func write(
            _ raw: UnsafeRawBufferPointer
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Write.Error) -> Int {
            var written = 0
            while written < raw.count {
                let remaining = unsafe UnsafeRawBufferPointer(rebasing: raw[written..<raw.count])
                let n = try unsafe Microsoft.Windows.`32`.Kernel.IO.Write.write(stream, from: remaining)
                written += Int(clamping: n)
            }
            return written
        }
    }

#endif
