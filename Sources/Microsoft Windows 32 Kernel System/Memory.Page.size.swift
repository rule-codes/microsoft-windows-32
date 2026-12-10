#if System
    import Memory

    #if os(Windows)
        internal import WinSDK

        extension Memory.Page {

            public static var size: Size {
                var info = unsafe SYSTEM_INFO()
                unsafe GetSystemInfo(&info)
                guard let size = unsafe UInt(exactly: info.dwPageSize), size > 0 else {
                    preconditionFailure("GetSystemInfo reported no page size")
                }
                return Size(_unchecked: Cardinal(size))
            }
        }

    #endif
#endif
