#if IO && os(Windows)
    internal import WinSDK

    extension Windows.`32`.Kernel.IO.Completion.Port.Cancel {

        public struct All: Sendable {
            let handle: UInt

            init(_ handle: UInt) {
                self.handle = handle
            }
        }
    }

    extension Windows.`32`.Kernel.IO.Completion.Port.Cancel.All {

        public func callAsFunction() {
            _ = Windows.`32`.Kernel.IO.Completion.Port.Cancel.all(handle)
        }

        public var status: Bool {
            if Windows.`32`.Kernel.IO.Completion.Port.Cancel.all(handle) {
                return true
            }
            return GetLastError()
                != Windows.`32`.Kernel.IO.Completion.Port.Error.Code.Lookup.notFound
        }
    }

#endif
