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

    extension Microsoft.Windows32.Kernel.Close {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Close.Test.Unit {
        @Test
        func `Close namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Close.self
        }
    }

    extension Microsoft.Windows32.Kernel.Close.Test.Unit {
        @Test
        func `close with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid

            do {
                try Microsoft.Windows32.Kernel.Close.close(invalid)
                Issue.record("Expected error")
            } catch {
            }
        }

        @Test
        func `close with invalid descriptor throws handle(.invalid)`() {
            let invalid = Kernel.Descriptor.invalid

            do {
                try Microsoft.Windows32.Kernel.Close.close(invalid)
                Issue.record("Expected error")
            } catch let error {
                if case .handle(.invalid) = error {

                } else {
                    Issue.record("Expected .handle(.invalid), got \(error)")
                }
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Close.Test.EdgeCase {
        @Test
        func `Kernel.Descriptor.invalid is detected`() {
            let invalid = Kernel.Descriptor.invalid
            let invalidIsValid = invalid.isValid
            #expect(!invalidIsValid)
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.Close Tests` {
        @Test
        func `refuses to close an invalid descriptor on every platform`() throws {
            #expect(throws: Microsoft.Windows32.Kernel.Close.Error.handle(.invalid)) {
                try Microsoft.Windows32.Kernel.Close.close(Microsoft.Windows32.Kernel.Descriptor.invalid)
            }
        }

        #if !os(Windows)
            @Test
            func `off Windows a descriptor closes without a call`() {
                #expect(throws: Never.self) {
                    try Microsoft.Windows32.Kernel.Close.close(Microsoft.Windows32.Kernel.Descriptor(_rawValue: 5))
                }
            }
        #endif

    }
#endif
