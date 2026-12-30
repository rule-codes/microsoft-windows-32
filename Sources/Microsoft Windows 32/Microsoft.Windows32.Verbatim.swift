#if os(Windows)
    public import WinSDK
#endif

extension Microsoft.Windows32 {

    package struct Verbatim {

        package let units: [UInt16]
    }
}

extension Microsoft.Windows32.Verbatim {

    package static let limit = 248

    package init?(full: [UInt16]) {
        guard full.count >= Self.limit, !Self.isDevice(full), Self.isAbsolute(full) else { return nil }
        if Self.isSeparator(full[0]) {
            units = Array(#"\\?\UNC\"#.utf16) + full.dropFirst(2)
        } else {
            units = Array(#"\\?\"#.utf16) + full
        }
    }

    package static func resolves(_ path: [UInt16]) -> Bool {
        guard !path.isEmpty, !isDevice(path) else { return false }
        return !(isAbsolute(path) && path.count < limit)
    }

    private static func isSeparator(_ unit: UInt16) -> Bool {
        unit == 0x5C || unit == 0x2F
    }

    private static func isDevice(_ path: [UInt16]) -> Bool {
        guard path.count >= 4, isSeparator(path[0]), isSeparator(path[3]) else { return false }
        if isSeparator(path[1]) { return path[2] == 0x3F || path[2] == 0x2E }
        return path[1] == 0x3F && path[2] == 0x3F
    }

    private static func isAbsolute(_ path: [UInt16]) -> Bool {
        if path.count >= 2, isSeparator(path[0]), isSeparator(path[1]) { return true }
        return path.count >= 3 && path[1] == 0x3A && isSeparator(path[2])
    }
}

#if os(Windows)
    extension Microsoft.Windows32.Verbatim {

        package static func withPath<R: ~Copyable, E: Swift.Error>(
            _ path: UnsafePointer<WCHAR>,
            _ body: (UnsafePointer<WCHAR>) throws(E) -> R
        ) throws(E) -> R {
            var length = 0
            while unsafe path[length] != 0 { length += 1 }
            let written = unsafe Array(UnsafeBufferPointer(start: path, count: length))
            guard resolves(written), let full = unsafe fullPath(path), let extended = Self(full: full) else {
                return try unsafe body(path)
            }
            let count = extended.units.count
            let buffer = UnsafeMutablePointer<WCHAR>.allocate(capacity: count + 1)
            unsafe buffer.initialize(repeating: 0, count: count + 1)
            for index in 0..<count {
                unsafe buffer[index] = extended.units[index]
            }
            defer {
                let code = GetLastError()
                unsafe buffer.deallocate()
                SetLastError(code)
            }
            return try unsafe body(UnsafePointer(buffer))
        }

        package static func withPath<R: ~Copyable, E: Swift.Error>(
            searched path: UnsafePointer<WCHAR>,
            _ body: (UnsafePointer<WCHAR>) throws(E) -> R
        ) throws(E) -> R {
            var length = 0
            while unsafe path[length] != 0 { length += 1 }
            guard unsafe isAbsolute(Array(UnsafeBufferPointer(start: path, count: length))) else {
                return try unsafe body(path)
            }
            return try unsafe withPath(path) { extended throws(E) -> R in
                try unsafe body(extended)
            }
        }

        package static func withPath<R: ~Copyable, E: Swift.Error>(
            optional path: UnsafePointer<WCHAR>?,
            _ body: (UnsafePointer<WCHAR>?) throws(E) -> R
        ) throws(E) -> R {
            guard let path = unsafe path else { return try unsafe body(nil) }
            return try unsafe withPath(path) { extended throws(E) -> R in
                try unsafe body(extended)
            }
        }

        private static func fullPath(_ path: UnsafePointer<WCHAR>) -> [WCHAR]? {
            let required = unsafe GetFullPathNameW(path, 0, nil, nil)
            guard required > 0 else { return nil }
            var buffer = [WCHAR](repeating: 0, count: Int(required))
            let written = unsafe GetFullPathNameW(path, required, &buffer, nil)
            guard written > 0, written < required else { return nil }
            return Array(buffer.prefix(Int(written)))
        }
    }
#endif
