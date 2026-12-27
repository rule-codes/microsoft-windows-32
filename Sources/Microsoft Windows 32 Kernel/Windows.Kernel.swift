#if Kernel
    import Microsoft_Windows_32

    #if os(Windows)
        public import WinSDK

        extension Microsoft.Windows32.Kernel.Descriptor {

            package static func owning(handle: HANDLE) -> Self {
                Self(_rawValue: UInt(bitPattern: handle))
            }

            package var handle: HANDLE? {
                unsafe Self.handle(from: _rawValue)
            }

            @inlinable
            package static func handle(from rawValue: UInt) -> HANDLE? {
                unsafe HANDLE(bitPattern: rawValue)
            }
        }
    #endif
#endif
