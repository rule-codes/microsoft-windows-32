#if IO && os(Windows)
    public import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Entry {

        public struct Bytes: Sendable {
            @usableFromInline
            let entry: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Entry

            @usableFromInline
            init(entry: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Entry) {
                self.entry = entry
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Entry.Bytes {

        @inlinable
        public var transferred: Microsoft.Windows.`32`.Kernel.File.Size {
            Microsoft.Windows.`32`.Kernel.File.Size(Int64(entry.raw.dwNumberOfBytesTransferred))
        }
    }

#endif
