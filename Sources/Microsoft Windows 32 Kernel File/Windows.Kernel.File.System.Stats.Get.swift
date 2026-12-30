#if File && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows32.Kernel.File.System.Stats {

        public static func get(
            path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.File.System.Stats.Error) -> Microsoft.Windows32.Kernel.File.System.Stats {
            try unsafe path.withUnsafePointer { ptr throws(Microsoft.Windows32.Kernel.File.System.Stats.Error) in
                let wpath = unsafe UnsafeRawPointer(ptr).assumingMemoryBound(to: WCHAR.self)
                var available = ULARGE_INTEGER()
                guard unsafe Microsoft.Windows32.Verbatim.withPath(wpath, { unsafe GetDiskFreeSpaceExW($0, &available, nil, nil) }) else {
                    throw .platform(
                        Error::Error(code: Error::Error.captureLastError())
                    )
                }
                return unsafe Microsoft.Windows32.Kernel.File.System.Stats(available: UInt64(available.QuadPart))
            }
        }
    }
#endif
