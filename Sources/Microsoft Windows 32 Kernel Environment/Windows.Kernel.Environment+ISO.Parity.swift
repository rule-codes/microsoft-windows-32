#if Environment && os(Windows)
    internal import WinSDK
    public import String

    extension Microsoft.Windows32.Kernel.Environment {

        public static func get(_ name: Swift.String) -> String::String? {
            guard let units = name.withCString(encodedAs: UTF16.self, { unsafe get(name: $0) }) else {
                return nil
            }
            do throws(String::String.Error) {
                return try String::String(units.span)
            } catch {
                return nil
            }
        }

        public static func set(
            _ name: Swift.String,
            to value: Swift.String,
            existing: Microsoft.Windows32.Kernel.Environment.Existing = .replaced
        ) throws(Microsoft.Windows32.Kernel.Environment.Error) {
            if existing == .kept {
                let exists = name.withCString(encodedAs: UTF16.self) { unsafe GetEnvironmentVariableW($0, nil, 0) != 0 }
                if exists {
                    return
                }
            }
            let ok = name.withCString(encodedAs: UTF16.self) { wname in
                value.withCString(encodedAs: UTF16.self) { wvalue in
                    unsafe SetEnvironmentVariableW(wname, wvalue)
                }
            }
            guard ok else {
                throw .current()
            }
        }

        public static func unset(_ name: Swift.String) throws(Microsoft.Windows32.Kernel.Environment.Error) {
            let ok = name.withCString(encodedAs: UTF16.self) { unsafe SetEnvironmentVariableW($0, nil) }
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

    extension Microsoft.Windows32.Kernel.Environment.Entries.Entry {

        public var name: String::String.Borrowed {
            @_lifetime(borrow self)
            borrowing get {
                let view = unsafe String::String.Borrowed(_name, count: Cardinal(UInt(_name.dropLast().count)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }

        public var value: String::String.Borrowed {
            @_lifetime(borrow self)
            borrowing get {
                let view = unsafe String::String.Borrowed(_value, count: Cardinal(UInt(_value.dropLast().count)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }
    }

#endif
