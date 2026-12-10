#if Environment && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows.`32`.Kernel.Environment {

        public static func get(_ name: Swift.String) -> String::String? {
            var wname = Array(name.utf16)
            wname.append(0)
            guard
                let units = wname.withUnsafeBufferPointer({ buf -> [UInt16]? in
                    let wptr = unsafe UnsafeRawPointer(buf.nonEmptyBaseAddress).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    return unsafe get(name: wptr)
                })
            else {
                return nil
            }
            return String::String(units.span)
        }

        public static func set(
            _ name: Swift.String,
            to value: Swift.String,
            existing: Microsoft.Windows.`32`.Kernel.Environment.Existing = .replaced
        ) throws(Microsoft.Windows.`32`.Kernel.Environment.Error) {

            var wname = Array(name.utf16)
            wname.append(0)
            var wvalue = Array(value.utf16)
            wvalue.append(0)
            if existing == .kept {
                let exists = wname.withUnsafeBufferPointer { buf in
                    let wptr = unsafe UnsafeRawPointer(buf.nonEmptyBaseAddress).assumingMemoryBound(
                        to: WCHAR.self
                    )
                    return unsafe GetEnvironmentVariableW(wptr, nil, 0) != 0
                }
                if exists {
                    return
                }
            }
            let ok = wname.withUnsafeBufferPointer { nameBuf in
                wvalue.withUnsafeBufferPointer { valueBuf in
                    unsafe SetEnvironmentVariableW(
                        UnsafeRawPointer(nameBuf.nonEmptyBaseAddress).assumingMemoryBound(to: WCHAR.self),
                        UnsafeRawPointer(valueBuf.nonEmptyBaseAddress).assumingMemoryBound(to: WCHAR.self)
                    )
                }
            }
            guard ok else {
                throw .current()
            }
        }

        public static func unset(_ name: Swift.String) throws(Microsoft.Windows.`32`.Kernel.Environment.Error) {
            var wname = Array(name.utf16)
            wname.append(0)
            let ok = wname.withUnsafeBufferPointer { buf in
                let wptr = unsafe UnsafeRawPointer(buf.nonEmptyBaseAddress).assumingMemoryBound(to: WCHAR.self)
                return unsafe SetEnvironmentVariableW(wptr, nil)
            }
            if !ok {
                if GetLastError() == DWORD(ERROR_ENVVAR_NOT_FOUND) {
                    return
                }
                throw .current()
            }
        }

        public static func entries() -> Entries? {
            Entries()
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Environment.Entries.Entry {

        public var name: String::String.Borrowed {
            @_lifetime(borrow self)
            borrowing get {
                let ptr = _name.withUnsafeBufferPointer { unsafe $0.nonEmptyBaseAddress }
                // swift-linter:disable:next count minus one
                // REASON: the buffer holds the C text with its NUL terminator, as GetEnvironmentStringsW gives it; the view is the text without the terminator.
                let view = unsafe String::String.Borrowed(ptr, count: Cardinal(UInt(_name.count - 1)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }

        public var value: String::String.Borrowed {
            @_lifetime(borrow self)
            borrowing get {
                let ptr = _value.withUnsafeBufferPointer { unsafe $0.nonEmptyBaseAddress }
                // swift-linter:disable:next count minus one
                // REASON: the buffer holds the C text with its NUL terminator, as GetEnvironmentStringsW gives it; the view is the text without the terminator.
                let view = unsafe String::String.Borrowed(ptr, count: Cardinal(UInt(_value.count - 1)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }
    }

#endif
