#if Terminal && os(Windows)
    internal import Error
    internal import Microsoft_Windows_32_Kernel_Console
    public import Terminal
    public import Terminal_Error
    package import WinSDK

    extension Terminal.Mode {

        public struct Sequences: Sendable, Hashable {

            public let stream: Terminal.Stream

            public init(stream: Terminal.Stream) {
                self.stream = stream
            }
        }
    }

    extension Terminal.Mode.Access {

        public var sequences: Terminal.Mode.Sequences {
            Terminal.Mode.Sequences(stream: raw.stream)
        }
    }

    extension Terminal.Mode.Sequences {

        public func enable() throws(Terminal.Error) {
            guard stream != .stdin else {
                throw Terminal.Error(operation: .enableVT, underlying: .unsupported)
            }
            try unsafe Self.enable(handle: stream.handle)
        }

        package static func enable(handle: HANDLE?) throws(Terminal.Error) {
            guard let mode = unsafe Microsoft.Windows32.Kernel.Console.getOutputMode(handle),
                unsafe Microsoft.Windows32.Kernel.Console.setOutputMode(
                    handle,
                    mode: mode.union([.enableProcessedOutput, .enableVirtualTerminalProcessing])
                )
            else {
                throw Terminal.Error(
                    operation: .enableVT,
                    underlying: .kernel(Error::Error(code: Error::Error.captureLastError()))
                )
            }
        }
    }

#endif
