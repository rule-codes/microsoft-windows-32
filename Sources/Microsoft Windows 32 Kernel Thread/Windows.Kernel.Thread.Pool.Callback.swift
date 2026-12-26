#if Kernel && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        public struct Callback: ~Copyable {

            package let instance: UInt

            package init(instance: UInt) {
                self.instance = instance
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool.Callback {

        @discardableResult
        public func mayRunLong() -> Bool {
            unsafe CallbackMayRunLong(OpaquePointer(bitPattern: instance))
        }
    }

#endif
