#if File && os(Windows)
    @_spi(Syscall) import Microsoft_Windows_32_Kernel
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Descriptor {

        public enum Standard: Sendable {
            case input
            case output
            case error
        }
    }

    extension Microsoft.Windows32.Kernel.Descriptor.Duplicate {

        public static func standard(
            _ stream: Microsoft.Windows32.Kernel.Descriptor.Standard
        ) throws(Error) -> Microsoft.Windows32.Kernel.Descriptor? {
            let which =
                switch stream {
                case .input: STD_INPUT_HANDLE
                case .output: STD_OUTPUT_HANDLE
                case .error: STD_ERROR_HANDLE
                }
            guard let handle = unsafe GetStdHandle(which), unsafe handle != INVALID_HANDLE_VALUE else { return nil }
            return Microsoft.Windows32.Kernel.Descriptor(_rawValue: try duplicate(UInt(bitPattern: handle)))
        }
    }
#endif
