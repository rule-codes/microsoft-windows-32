#if File && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows32.Kernel.File {

        public enum Copy {}
    }

    extension Microsoft.Windows32.Kernel.File.Copy {

        public static func copy(
            from source: borrowing Path,
            to destination: borrowing Path,
            existing: Microsoft.Windows32.Kernel.File.Existing = .kept
        ) throws(Error) {
            try unsafe source.view.withUnsafePointer { srcPtr throws(Error) in
                try unsafe destination.view.withUnsafePointer { dstPtr throws(Error) in
                    unsafe try copy(
                        from: srcPtr,
                        to: dstPtr,
                        existing: existing
                    )
                }
            }
        }

        @unsafe
        public static func copy(
            from source: UnsafePointer<Path.Char>,
            to destination: UnsafePointer<Path.Char>,
            existing: Microsoft.Windows32.Kernel.File.Existing = .kept
        ) throws(Error) {
            let wSource = unsafe UnsafeRawPointer(source).assumingMemoryBound(to: WCHAR.self)
            let wDest = unsafe UnsafeRawPointer(destination).assumingMemoryBound(to: WCHAR.self)

            let failIfExists = existing == .kept

            let copied = unsafe Microsoft.Windows32.Verbatim.withPath(wSource) { from in
                unsafe Microsoft.Windows32.Verbatim.withPath(wDest) { to in
                    unsafe CopyFileW(from, to, failIfExists)
                }
            }
            guard copied else {
                throw Error(fromLastError: Error::Error.captureLastError())
            }
        }

        public static func file(
            source: borrowing Path.Borrowed,
            destination: borrowing Path.Borrowed
        ) throws(Microsoft.Windows32.Kernel.File.Clone.Error.Syscall) {
            try unsafe source.withUnsafePointer {
                srcPtr throws(Microsoft.Windows32.Kernel.File.Clone.Error.Syscall) in
                try unsafe destination.withUnsafePointer {
                    dstPtr throws(Microsoft.Windows32.Kernel.File.Clone.Error.Syscall) in
                    let wSource = unsafe UnsafeRawPointer(srcPtr).assumingMemoryBound(to: WCHAR.self)
                    let wDest = unsafe UnsafeRawPointer(dstPtr).assumingMemoryBound(to: WCHAR.self)
                    let copied = unsafe Microsoft.Windows32.Verbatim.withPath(wSource) { from in
                        unsafe Microsoft.Windows32.Verbatim.withPath(wDest) { to in
                            unsafe CopyFileW(from, to, true)
                        }
                    }
                    guard copied else {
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
