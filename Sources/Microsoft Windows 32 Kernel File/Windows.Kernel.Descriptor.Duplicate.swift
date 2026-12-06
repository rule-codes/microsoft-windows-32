#if File && os(Windows)
    @_spi(Syscall) import Microsoft_Windows_32_Kernel
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate {

        package static func duplicate(_ handle: UInt) throws(Error) -> UInt {
            let currentProcess = GetCurrentProcess()
            var newHandle: HANDLE? = nil

            let success = DuplicateHandle(
                currentProcess,
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle),
                currentProcess,
                &newHandle,
                0,
                false,
                DWORD(DUPLICATE_SAME_ACCESS)
            )

            guard success, let newHandle else {
                throw .current()
            }

            return UInt(bitPattern: newHandle)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate {

        public static func duplicate(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Error) -> Microsoft.Windows.`32`.Kernel.Descriptor {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            let newHandle = try duplicate(descriptor._rawValue)
            return Microsoft.Windows.`32`.Kernel.Descriptor(_rawValue: newHandle)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate.Error {

        @usableFromInline
        internal static func current() -> Self {
            let code = Error::Error.captureLastError()
            if let e = Microsoft.Windows.`32`.Kernel.Descriptor.Validity.Error(code: code) {
                return .handle(e)
            }
            return .platform(Error::Error(code: code))
        }
    }

#endif
