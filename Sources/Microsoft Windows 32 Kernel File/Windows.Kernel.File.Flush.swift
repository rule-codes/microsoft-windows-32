#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.File.Flush {

        package static func flush(_ handle: UInt) throws(Microsoft.Windows.`32`.Kernel.File.Flush.Error) {
            guard unsafe FlushFileBuffers(Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: handle)) else {
                throw .current()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Flush {

        public static func flush(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Flush.Error) {
            guard descriptor.isValid else {
                throw .handle(.invalid)
            }
            try flush(descriptor._rawValue)
        }

        public static func flushData(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Flush.Error) {
            try flush(descriptor)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.File.Flush.Error {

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
