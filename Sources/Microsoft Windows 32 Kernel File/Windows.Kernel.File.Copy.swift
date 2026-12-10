#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File {

        @frozen public enum Copy {}
    }

    extension Microsoft.Windows.`32`.Kernel.File.Copy {

        public static func copy(
            from source: borrowing Path,
            to destination: borrowing Path,
            existing: Microsoft.Windows.`32`.Kernel.File.Existing = .kept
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

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func copy(
            from source: UnsafePointer<Path.Char>,
            to destination: UnsafePointer<Path.Char>,
            existing: Microsoft.Windows.`32`.Kernel.File.Existing = .kept
        ) throws(Error) {
            let wSource = unsafe UnsafeRawPointer(source).assumingMemoryBound(to: WCHAR.self)
            let wDest = unsafe UnsafeRawPointer(destination).assumingMemoryBound(to: WCHAR.self)

            let failIfExists = existing == .kept

            guard unsafe CopyFileW(wSource, wDest, failIfExists) else {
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
                    let wSource = unsafe UnsafeRawPointer(srcPtr).assumingMemoryBound(to: WCHAR.self)
                    let wDest = unsafe UnsafeRawPointer(dstPtr).assumingMemoryBound(to: WCHAR.self)
                    guard unsafe CopyFileW(wSource, wDest, true) else {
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
