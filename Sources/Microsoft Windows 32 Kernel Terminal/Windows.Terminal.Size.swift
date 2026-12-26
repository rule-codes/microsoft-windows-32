#if Terminal && os(Windows)
    internal import Error
    internal import Microsoft_Windows_32_Kernel_Console
    public import Terminal
    public import Terminal_Error
    package import WinSDK

    extension Terminal.Size {

        public static func query(stream: Terminal.Stream = .stdout) throws(Terminal.Error) -> Self {
            try unsafe query(handle: stream.handle)
        }

        package static func query(handle: HANDLE?) throws(Terminal.Error) -> Self {
            guard let window = unsafe Microsoft.Windows32.Kernel.Console.getScreenBufferInfo(handle)?.window else {
                throw Terminal.Error(
                    operation: .querySize,
                    underlying: .kernel(Error::Error(code: Error::Error.captureLastError()))
                )
            }
            return Self(
                rows: UInt16(clamping: window.bottom - window.top + 1),
                columns: UInt16(clamping: window.right - window.left + 1)
            )
        }
    }

#endif
