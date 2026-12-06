#if File && os(Windows)
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File {

        public enum Copy {}
    }

    extension Microsoft.Windows.`32`.Kernel.File.Copy {

        public static func copy(
            from source: borrowing Path,
            to destination: borrowing Path,
            existing: Microsoft.Windows.`32`.Kernel.File.Existing = .kept
        ) throws(Error) {
            try unsafe source.view.withUnsafePointer { srcPtr throws(Error) in
                try unsafe destination.view.withUnsafePointer { dstPtr throws(Error) in
                    try copy(
                        from: srcPtr,
                        to: dstPtr,
                        existing: existing
                    )
                }
            }
        }

        public static func copy(
            from source: UnsafePointer<Path.Char>,
            to destination: UnsafePointer<Path.Char>,
            existing: Microsoft.Windows.`32`.Kernel.File.Existing = .kept
        ) throws(Error) {
            let wSource = UnsafeRawPointer(source).assumingMemoryBound(to: WCHAR.self)
            let wDest = UnsafeRawPointer(destination).assumingMemoryBound(to: WCHAR.self)

            let failIfExists = existing == .kept

            guard CopyFileW(wSource, wDest, failIfExists) else {
                throw Error(fromLastError: Error::Error.captureLastError())
            }
        }

        public static func file(
            source: borrowing Path.Borrowed,
            destination: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.File.Clone.Error.Syscall) {
            try unsafe source.withUnsafePointer {
                srcPtr throws(Microsoft.Windows.`32`.Kernel.File.Clone.Error.Syscall) in
                try unsafe destination.withUnsafePointer {
                    dstPtr throws(Microsoft.Windows.`32`.Kernel.File.Clone.Error.Syscall) in
                    let wSource = UnsafeRawPointer(srcPtr).assumingMemoryBound(to: WCHAR.self)
                    let wDest = UnsafeRawPointer(dstPtr).assumingMemoryBound(to: WCHAR.self)
                    guard CopyFileW(wSource, wDest, true) else {
                        throw .platform(
                            code: Error::Error.captureLastError(),
                            operation: .copyfile
                        )
                    }
                }
            }
        }
    }

#endif
