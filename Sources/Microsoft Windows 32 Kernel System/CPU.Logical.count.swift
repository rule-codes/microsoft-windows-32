#if System
    import CPU

    #if os(Windows)
        internal import WinSDK

        extension CPU.Logical {

            public static var count: Count {
                let value = GetActiveProcessorCount(WORD(ALL_PROCESSOR_GROUPS))
                guard value > 0, let count = UInt(exactly: value) else {
                    return Count(_unchecked: Cardinal(1 as UInt))
                }
                return Count(_unchecked: Cardinal(count))
            }
        }

    #endif
#endif
