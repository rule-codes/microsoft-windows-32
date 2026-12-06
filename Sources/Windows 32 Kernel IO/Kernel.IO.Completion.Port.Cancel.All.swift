#if IO && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        public struct All: Sendable {
            let handle: UInt

            init(_ handle: UInt) {
                self.handle = handle
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.All {

        public func callAsFunction() {
            _ = Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.all(handle)
        }

        public var status: Bool {
            if Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.all(handle) {
                return true
            }
            return GetLastError()
                != Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error.Code.Lookup.notFound
        }
    }

#endif
