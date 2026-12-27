#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.File.Find {

        @frozen public struct Handle: ~Copyable, Sendable {
            package let _raw: UInt

            package init(_raw: UInt) {
                self._raw = _raw
            }

            deinit {
                _ = unsafe FindClose(HANDLE(bitPattern: _raw))
            }
        }
    }

#endif
