#if File
    #if os(Windows)
        internal import WinSDK
    #endif

    extension Microsoft.Windows.`32`.Kernel.Close {

        internal static func close(_ handle: UInt) -> Bool {
            #if os(Windows)
                guard let pointer = unsafe UnsafeMutableRawPointer(bitPattern: handle) else {
                    return false
                }
                return unsafe CloseHandle(pointer)
            #else
                return false
            #endif
        }
    }
#endif
