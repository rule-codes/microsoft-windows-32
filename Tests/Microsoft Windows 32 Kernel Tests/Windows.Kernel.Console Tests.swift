#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @testable import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Clock
    import Microsoft_Windows_32_Kernel_Lock
    import Microsoft_Windows_32_Kernel_Console
    import Microsoft_Windows_32_Kernel_Directory
    import Microsoft_Windows_32_Kernel_Environment
    import Microsoft_Windows_32_Kernel_File
    import Microsoft_Windows_32_Kernel_IO
    import Microsoft_Windows_32_Kernel_Terminal
    import Microsoft_Windows_32_Kernel_Memory_Map
    import Microsoft_Windows_32_Kernel_Process
    import Microsoft_Windows_32_Kernel_Socket
    import Microsoft_Windows_32_Kernel_System
    import Microsoft_Windows_32_Kernel_Thread
    import Microsoft_Windows_32_Kernel_Time
    import Error
    import Path
    import Clock
    import Random
    import CPU
    import Memory

    extension Microsoft.Windows.`32`.Kernel.Console {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console.Test.Unit {
        @Test
        func `Console namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Console.self
        }

        @Test
        func `Console.InputMode type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Console.InputMode.self
        }

        @Test
        func `Console.OutputMode type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Console.OutputMode.self
        }

        @Test
        func `Console.ScreenBufferInfo type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Console.ScreenBufferInfo.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console.Test.Unit {
        @Test
        func `standardInput returns handle`() {

            _ = unsafe Microsoft.Windows.`32`.Kernel.Console.standardInput()
        }

        @Test
        func `standardOutput returns handle`() {
            _ = unsafe Microsoft.Windows.`32`.Kernel.Console.standardOutput()
        }

        @Test
        func `standardError returns handle`() {
            _ = unsafe Microsoft.Windows.`32`.Kernel.Console.standardError()
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console.Test.Unit {
        @Test
        func `InputMode.enableLineInput exists`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.InputMode.enableLineInput
            #expect(mode.rawValue == DWORD(ENABLE_LINE_INPUT))
        }

        @Test
        func `InputMode.enableEchoInput exists`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.InputMode.enableEchoInput
            #expect(mode.rawValue == DWORD(ENABLE_ECHO_INPUT))
        }

        @Test
        func `InputMode.enableProcessedInput exists`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.InputMode.enableProcessedInput
            #expect(mode.rawValue == DWORD(ENABLE_PROCESSED_INPUT))
        }

        @Test
        func `InputMode.enableVirtualTerminalInput exists`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.InputMode.enableVirtualTerminalInput
            #expect(mode.rawValue == DWORD(ENABLE_VIRTUAL_TERMINAL_INPUT))
        }

        @Test
        func `InputMode.default is combination`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.InputMode.default
            #expect(mode.contains(.enableLineInput))
            #expect(mode.contains(.enableEchoInput))
            #expect(mode.contains(.enableProcessedInput))
        }

        @Test
        func `InputMode.raw is empty`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.InputMode.raw
            #expect(mode.rawValue == 0)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console.Test.Unit {
        @Test
        func `OutputMode.enableProcessedOutput exists`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.OutputMode.enableProcessedOutput
            #expect(mode.rawValue == DWORD(ENABLE_PROCESSED_OUTPUT))
        }

        @Test
        func `OutputMode.enableWrapAtEolOutput exists`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.OutputMode.enableWrapAtEolOutput
            #expect(mode.rawValue == DWORD(ENABLE_WRAP_AT_EOL_OUTPUT))
        }

        @Test
        func `OutputMode.enableVirtualTerminalProcessing exists`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.OutputMode.enableVirtualTerminalProcessing
            #expect(mode.rawValue == DWORD(ENABLE_VIRTUAL_TERMINAL_PROCESSING))
        }

        @Test
        func `OutputMode.default is combination`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.OutputMode.default
            #expect(mode.contains(.enableProcessedOutput))
            #expect(mode.contains(.enableWrapAtEolOutput))
        }

        @Test
        func `OutputMode.ansi includes VT processing`() {
            let mode = Microsoft.Windows.`32`.Kernel.Console.OutputMode.ansi
            #expect(mode.contains(.enableVirtualTerminalProcessing))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Console.Test.EdgeCase {
        @Test
        func `InputMode can be combined`() {
            var mode = Microsoft.Windows.`32`.Kernel.Console.InputMode.enableLineInput
            mode.insert(.enableEchoInput)
            #expect(mode.contains(.enableLineInput))
            #expect(mode.contains(.enableEchoInput))
        }

        @Test
        func `OutputMode can be combined`() {
            var mode = Microsoft.Windows.`32`.Kernel.Console.OutputMode.enableProcessedOutput
            mode.insert(.enableVirtualTerminalProcessing)
            #expect(mode.contains(.enableProcessedOutput))
            #expect(mode.contains(.enableVirtualTerminalProcessing))
        }

        @Test
        func `isConsole returns bool for invalid handle`() {
            let result = unsafe Microsoft.Windows.`32`.Kernel.Console.isConsole(INVALID_HANDLE_VALUE)
            #expect(!result)
        }
    }

#endif
