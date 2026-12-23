#if File && os(Windows)
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.File.Find {

        // SAFETY: a non-copyable owner of one FindFirstFileW handle, so one owner at a time uses it; a find handle is not bound to the thread that opened it.
        @safe @frozen public struct Handle: ~Copyable, @unchecked Sendable {
            package var _raw: UnsafeMutableRawPointer

            package init(_raw: UnsafeMutableRawPointer) {
                unsafe self._raw = unsafe _raw
            }

            deinit {
                _ = unsafe FindClose(_raw)
            }
        }
    }

#endif
