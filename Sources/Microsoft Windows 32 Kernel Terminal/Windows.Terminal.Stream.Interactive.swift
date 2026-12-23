#if Terminal && os(Windows)
    internal import Microsoft_Windows_32_Kernel_Console
    public import Terminal

    extension Terminal.Stream.Interactive {

        public func callAsFunction() -> Bool {
            unsafe Microsoft.Windows32.Kernel.Console.isConsole(stream.handle)
        }
    }

#endif
