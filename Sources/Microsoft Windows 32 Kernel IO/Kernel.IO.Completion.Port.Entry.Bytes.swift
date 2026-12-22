#if IO && os(Windows)
    internal import Error
    public import WinSDK

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Entry {

        @frozen public struct Bytes: Sendable {
            @usableFromInline
            let entry: Microsoft.Windows32.Kernel.IO.Completion.Port.Entry

            @usableFromInline
            init(entry: Microsoft.Windows32.Kernel.IO.Completion.Port.Entry) {
                self.entry = entry
            }
        }
    }

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Entry.Bytes {

        @inlinable
        public var transferred: Microsoft.Windows32.Kernel.File.Size {
            unsafe Microsoft.Windows32.Kernel.File.Size(Int64(entry.raw.dwNumberOfBytesTransferred))
        }
    }

#endif
