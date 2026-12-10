#if Environment && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Environment {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func get(
            name: UnsafePointer<UInt16>,
            into buffer: UnsafeMutableBufferPointer<UInt16>
        ) throws(Microsoft.Windows.`32`.Kernel.Environment.Error) -> Cardinal {
            let wbuffer = unsafe UnsafeMutableRawPointer(buffer.nonEmptyBaseAddress).assumingMemoryBound(
                to: WCHAR.self
            )
            let result = unsafe GetEnvironmentVariableW(name, wbuffer, DWORD(buffer.count))

            if result == 0 {
                throw .current()
            }

            if result > buffer.count {
                throw .platform(
                    Error::Error(code: .win32(DWORD(ERROR_INSUFFICIENT_BUFFER)))
                )
            }

            return Cardinal(UInt(result))
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func get(
            name: UnsafePointer<UInt16>
        ) -> [UInt16]? {

            let requiredSize = unsafe GetEnvironmentVariableW(name, nil, 0)
            if requiredSize == 0 {
                return nil
            }

            var buffer = [UInt16](repeating: 0, count: Int(requiredSize))
            let result = buffer.withUnsafeMutableBufferPointer { bufferPtr in
                let wbuffer = unsafe UnsafeMutableRawPointer(bufferPtr.nonEmptyBaseAddress).assumingMemoryBound(
                    to: WCHAR.self
                )
                return unsafe GetEnvironmentVariableW(name, wbuffer, DWORD(bufferPtr.count))
            }

            if result == 0 {
                return nil
            }

            return Array(buffer.prefix(Int(result)))
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func set(
            name: UnsafePointer<UInt16>,
            value: UnsafePointer<UInt16>
        ) throws(Microsoft.Windows.`32`.Kernel.Environment.Error) {
            guard unsafe SetEnvironmentVariableW(name, value) else {
                throw .current()
            }
        }

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func unset(
            name: UnsafePointer<UInt16>
        ) throws(Microsoft.Windows.`32`.Kernel.Environment.Error) {
            guard unsafe SetEnvironmentVariableW(name, nil) else {
                let error = GetLastError()
                if error == DWORD(ERROR_ENVVAR_NOT_FOUND) {
                    return
                }
                throw .current()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Environment.Error {

        @usableFromInline
        internal static func current() -> Self {
            Self(code: Error::Error.captureLastError())
        }
    }

#endif
