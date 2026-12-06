#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @testable import Windows_32_Kernel
    import Windows_32_Kernel_Clock
    import Windows_32_Kernel_Lock
    import Windows_32_Kernel_Console
    import Windows_32_Kernel_Directory
    import Windows_32_Kernel_Environment
    import Windows_32_Kernel_File
    import Windows_32_Kernel_IO
    import Windows_32_Kernel_Terminal
    import Windows_32_Kernel_Memory_Map
    import Windows_32_Kernel_Process
    import Windows_32_Kernel_Socket
    import Windows_32_Kernel_System
    import Windows_32_Kernel_Thread
    import Windows_32_Kernel_Time
    import Error
    import Path
    import Clock
    import Random
    import CPU
    import Memory

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate.Test.Unit {
        @Test
        func `Dup namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate.Test.Unit {
        @Test
        func `dup with invalid descriptor throws handle error`() {
            let invalid = Kernel.Descriptor.invalid

            #expect(throws: Kernel.Descriptor.Duplicate.Error.self) {
                _ = try Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate.duplicate(invalid)
            }
        }

        @Test
        func `dup with invalid descriptor throws handle(.invalid)`() {
            let invalid = Kernel.Descriptor.invalid

            do {
                _ = try Microsoft.Windows.`32`.Kernel.Descriptor.Duplicate.duplicate(invalid)
                Issue.record("Expected error")
            } catch let error as Kernel.Descriptor.Duplicate.Error {
                if case .handle(.invalid) = error {

                } else {
                    Issue.record("Expected .handle(.invalid), got \(error)")
                }
            } catch {
                Issue.record("Unexpected error type: \(error)")
            }
        }
    }

#endif
