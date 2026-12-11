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

            let descriptor = unsafe Microsoft.Windows.`32`.Kernel.Descriptor.owning(handle: INVALID_HANDLE_VALUE)
            let isValid = descriptor.isValid
            #expect(!isValid)
        }

        @Test
        func `owning(handle:) round-trips the same raw HANDLE bit pattern`() {
            let invalid = Kernel.Descriptor.invalid
            let originalHandle = unsafe invalid.handle

            let descriptor = unsafe Microsoft.Windows.`32`.Kernel.Descriptor.owning(handle: originalHandle)
            let actualHandle = unsafe descriptor.handle
            let actualRawValue = descriptor._rawValue
            let expectedRawValue = invalid._rawValue
            unsafe #expect(actualHandle == originalHandle)
            #expect(actualRawValue == expectedRawValue)
        }
    }

#endif
