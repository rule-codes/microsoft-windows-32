#if os(Windows)
    public import WinSDK
    public import Microsoft_Windows_32

    extension Microsoft_Windows_32::Windows {

        public enum Interop {}
    }

    extension Microsoft_Windows_32::Windows.Interop {

        @inline(always)
        package static func dword(_ value: UInt32) -> DWORD { value }

        @inline(always)
        package static func dword(_ value: Int32) -> DWORD { DWORD(bitPattern: value) }
    }

    extension Microsoft_Windows_32::Windows.Interop {

        @inline(always)
        package static func mask(_ value: UInt32) -> DWORD { value }

        @inline(always)
        package static func mask(_ value: Int32) -> DWORD { DWORD(bitPattern: value) }
    }

    extension Microsoft_Windows_32::Windows.Interop {

        @inline(always)
        public static func ok(_ value: Bool) -> Bool { value }

        @inline(always)
        public static func ok(_ value: BOOLEAN) -> Bool { value != 0 }
    }
#endif
