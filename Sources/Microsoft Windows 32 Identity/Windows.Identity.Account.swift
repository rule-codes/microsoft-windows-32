#if os(Windows)
    internal import WinSDK
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Identity {

        public enum Account {}
    }

    extension Microsoft.Windows.`32`.Identity.Account {

        public static var name: String? {
            var count = DWORD(UNLEN + 1)
            var buffer = [WCHAR](repeating: 0, count: Int(count))
            let given = unsafe buffer.withUnsafeMutableBufferPointer { pointer in
                unsafe GetUserNameW(pointer.baseAddress, &count)
            }
            guard given, count > 1 else { return nil }
            return String(decoding: buffer.prefix(Int(count) - 1), as: UTF16.self)
        }
    }

#endif
