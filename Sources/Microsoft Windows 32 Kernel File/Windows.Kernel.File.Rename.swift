#if File && os(Windows)
    internal import WinSDK
    internal import String

    extension Microsoft.Windows32.Kernel.File {

        public enum Rename {}
    }

    extension Microsoft.Windows32.Kernel.File.Rename {

        public static func atomic(
            from source: borrowing Path,
            to destination: borrowing Path,
            existing: Microsoft.Windows32.Kernel.File.Existing
        ) throws(Error) {
            try unsafe source.view.withUnsafePointer { srcPtr throws(Error) in
                try unsafe destination.view.withUnsafePointer { dstPtr throws(Error) in
                    unsafe try atomic(
                        from: srcPtr,
                        to: dstPtr,
                        existing: existing
                    )
                }
            }
        }

        @unsafe
        public static func atomic(
            from source: UnsafePointer<Path.Char>,
            to destination: UnsafePointer<Path.Char>,
            existing: Microsoft.Windows32.Kernel.File.Existing
        ) throws(Error) {
            let wSource = unsafe UnsafeRawPointer(source).assumingMemoryBound(to: WCHAR.self)
            let wDest = unsafe UnsafeRawPointer(destination).assumingMemoryBound(to: WCHAR.self)

            let handle = unsafe Microsoft.Windows32.Verbatim.withPath(wSource) { path in
                unsafe CreateFileW(
                    path,
                    DWORD(DELETE) | DWORD(SYNCHRONIZE),
                    DWORD(FILE_SHARE_READ) | DWORD(FILE_SHARE_WRITE) | DWORD(FILE_SHARE_DELETE),
                    nil,
                    DWORD(OPEN_EXISTING),
                    DWORD(FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT),
                    nil
                )
            }

            guard unsafe handle != INVALID_HANDLE_VALUE else {
                throw .current()
            }
            defer { _ = unsafe CloseHandle(handle) }

            try unsafe Microsoft.Windows32.Verbatim.withPath(wDest) { destination throws(Self.Error) in
                var destLength = 0
                var ptr = unsafe destination
                while unsafe ptr.pointee != 0 {
                    guard destLength < 32_767 else {
                        throw Self.Error(code: .win32(UInt32(ERROR_FILENAME_EXCED_RANGE)))
                    }
                    destLength += 1
                    unsafe ptr += 1
                }

                guard let fileNameOffset = unsafe MemoryLayout<FILE_RENAME_INFO>.offset(of: \.FileName) else {
                    throw .notSupported
                }

                let nameByteCount = (destLength + 1) * MemoryLayout<WCHAR>.size
                let totalSize = fileNameOffset + nameByteCount

                let alignment = unsafe max(
                    MemoryLayout<FILE_RENAME_INFO>.alignment,
                    MemoryLayout<WCHAR>.alignment
                )
                let buffer = UnsafeMutableRawPointer.allocate(
                    byteCount: totalSize,
                    alignment: alignment
                )
                defer { unsafe buffer.deallocate() }

                let headerSize = unsafe MemoryLayout<FILE_RENAME_INFO>.size
                unsafe buffer.initializeMemory(
                    as: UInt8.self,
                    repeating: 0,
                    count: min(headerSize, totalSize)
                )

                let info = unsafe buffer.assumingMemoryBound(to: FILE_RENAME_INFO.self)
                unsafe info.pointee.Flags =
                    existing == .replaced
                    ? DWORD(FILE_RENAME_FLAG_REPLACE_IF_EXISTS) | DWORD(FILE_RENAME_FLAG_POSIX_SEMANTICS)
                    : 0
                unsafe info.pointee.RootDirectory = nil
                unsafe info.pointee.FileNameLength = DWORD(nameByteCount - MemoryLayout<WCHAR>.size)

                // SAFETY: FILE_RENAME_INFO ends in a C flexible array; its name starts at fileNameOffset within the totalSize bytes allocated above.
                let fileNamePtr = unsafe buffer.advanced(by: fileNameOffset).assumingMemoryBound(
                    to: WCHAR.self
                )
                var srcPtr = unsafe destination
                var dstIdx = 0
                while unsafe srcPtr.pointee != 0 {
                    unsafe fileNamePtr[dstIdx] = unsafe srcPtr.pointee
                    unsafe srcPtr += 1
                    dstIdx += 1
                }
                unsafe fileNamePtr[dstIdx] = 0

                let success = unsafe SetFileInformationByHandle(
                    handle,
                    FileRenameInfoEx,
                    buffer,
                    DWORD(totalSize)
                )

                guard success else {
                    throw .current()
                }
            }
        }
    }

#endif
