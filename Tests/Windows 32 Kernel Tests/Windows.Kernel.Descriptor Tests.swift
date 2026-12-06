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

    extension Microsoft.Windows.`32`.Kernel.Descriptor {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Descriptor.Test.Unit {
        @Test
        func `owning(handle:) exists and constructs a descriptor from a raw HANDLE`() {

            let descriptor = Microsoft.Windows.`32`.Kernel.Descriptor.owning(handle: INVALID_HANDLE_VALUE)
            let isValid = descriptor.isValid
            #expect(!isValid)
        }

        @Test
        func `owning(handle:) round-trips the same raw HANDLE bit pattern`() {
            let invalid = Kernel.Descriptor.invalid
            let originalHandle = invalid.handle

            let descriptor = Microsoft.Windows.`32`.Kernel.Descriptor.owning(handle: originalHandle)
            let actualHandle = descriptor.handle
            let actualRawValue = descriptor._rawValue
            let expectedRawValue = invalid._rawValue
            #expect(actualHandle == originalHandle)
            #expect(actualRawValue == expectedRawValue)
        }
    }

#endif
