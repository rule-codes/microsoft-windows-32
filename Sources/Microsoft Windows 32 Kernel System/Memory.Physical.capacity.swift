#if System
    import Memory

    #if os(Windows)
        internal import WinSDK

        extension Memory.Physical {

            public static var capacity: Memory.Capacity {
                var status = MEMORYSTATUSEX()
                status.dwLength = DWORD(MemoryLayout<MEMORYSTATUSEX>.size)
                guard unsafe GlobalMemoryStatusEx(&status) else {
                    return Memory.Capacity(_unchecked: Cardinal(0 as UInt))
                }
                guard let bytes = UInt(exactly: status.ullTotalPhys) else {
                    preconditionFailure("Memory capacity is not representable as UInt")
                }
                return Memory.Capacity(_unchecked: Cardinal(bytes))
            }
        }

    #endif
#endif
