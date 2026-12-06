#if IO && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.Pending {

        public struct Result: Sendable {
            let succeeded: Bool
            let lastError: DWORD
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Cancel.Pending.Result {

        public func callAsFunction() {}

        public var status: Bool {
            if succeeded {
                return true
            }
            return lastError != Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error.Code.Lookup.notFound
        }
    }

#endif
