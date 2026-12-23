#if Terminal && os(Windows)
    internal import Microsoft_Windows_32_Kernel_Console
    import Terminal
    package import WinSDK

    extension Terminal.Stream {

        package var handle: HANDLE? {
            switch self {
            case .stdin: unsafe Microsoft.Windows32.Kernel.Console.standardInput()
            case .stdout: unsafe Microsoft.Windows32.Kernel.Console.standardOutput()
            case .stderr: unsafe Microsoft.Windows32.Kernel.Console.standardError()
            }
        }
    }

#endif
