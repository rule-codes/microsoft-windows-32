#if Kernel && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Thread {

        public final class Index: Sendable {
            private let index: DWORD

            public init() throws(Microsoft.Windows32.Kernel.Thread.Error) {
                let index = TlsAlloc()
                guard index != DWORD.max else {
                    throw .index(Error::Error(code: Error::Error.captureLastError()))
                }
                self.index = index
            }

            deinit {
                _ = TlsFree(index)
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Index {

        @unsafe
        public var value: UnsafeMutableRawPointer? {
            get {
                unsafe TlsGetValue(index)
            }
            set {
                _ = unsafe TlsSetValue(index, newValue)
            }
        }
    }

#endif
