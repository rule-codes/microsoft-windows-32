#if File && os(Windows)
    @_spi(Syscall) import Microsoft_Windows_32_Kernel
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Descriptor.Duplicate {

        package static func duplicate(_ handle: UInt) throws(Error) -> UInt {
            let currentProcess = unsafe GetCurrentProcess()
            var newHandle: HANDLE? = nil

            let success = unsafe DuplicateHandle(
                currentProcess,
                Microsoft.Windows32.Kernel.Descriptor.handle(from: handle),
                currentProcess,
                &newHandle,
                0,
                false,
                DWORD(DUPLICATE_SAME_ACCESS)
            )

            guard success, let newHandle = unsafe newHandle else {
                throw .current()
            }

            return UInt(bitPattern: newHandle)
        }
    }

    extension Microsoft.Windows32.Kernel.Descriptor.Duplicate {

        public static func duplicate(
            _ descriptor: borrowing Microsoft.Windows32.Kernel.Descriptor
        ) throws(Error) -> Microsoft.Windows32.Kernel.Descriptor {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            let newHandle = try duplicate(descriptor._rawValue)
            return Microsoft.Windows32.Kernel.Descriptor(_rawValue: newHandle)
        }
    }

    extension Microsoft.Windows32.Kernel.Descriptor.Duplicate {

        public static func duplicate(
            rawValue: UInt
        ) throws(Error) -> Microsoft.Windows32.Kernel.Descriptor {
            Microsoft.Windows32.Kernel.Descriptor(_rawValue: try duplicate(rawValue))
        }
    }

    extension Microsoft.Windows32.Kernel.Descriptor.Duplicate.Error {

        @usableFromInline
        internal static func current() -> Self {
            let code = Error::Error.captureLastError()
            if let e = Microsoft.Windows32.Kernel.Descriptor.Validity.Error(code: code) {
                return .handle(e)
            }
            return .platform(Error::Error(code: code))
        }
    }

#endif
