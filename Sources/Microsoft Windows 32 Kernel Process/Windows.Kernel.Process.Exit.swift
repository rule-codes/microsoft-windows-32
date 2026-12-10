#if File && os(Windows)
    internal import CRT
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Process {

        @frozen public enum Exit {}
    }

    extension Microsoft.Windows.`32`.Kernel.Process.Exit {

        public static func now(_ exitCode: UInt32) -> Never {
            ExitProcess(exitCode)
        }

        public static func normal(_ status: Int32) -> Never {
            CRT.exit(status)
        }
    }

#endif
