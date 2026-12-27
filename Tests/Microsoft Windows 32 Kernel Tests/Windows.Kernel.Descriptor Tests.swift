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

    extension Microsoft.Windows32.Kernel.Descriptor {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Descriptor.Test.Unit {
        @Test
        func `owning(handle:) exists and constructs a descriptor from a raw HANDLE`() {

            let descriptor = unsafe Microsoft.Windows32.Kernel.Descriptor.owning(handle: INVALID_HANDLE_VALUE)
            let isValid = descriptor.isValid
            #expect(!isValid)
        }

        @Test
        func `owning(handle:) round-trips the same raw HANDLE bit pattern`() throws {
            let invalid = Kernel.Descriptor.invalid
            let originalHandle = try unsafe #require(invalid.handle)

            let descriptor = unsafe Microsoft.Windows32.Kernel.Descriptor.owning(handle: originalHandle)
            let actualHandle = unsafe descriptor.handle
            let actualRawValue = descriptor._rawValue
            let expectedRawValue = invalid._rawValue
            unsafe #expect(actualHandle == originalHandle)
            #expect(actualRawValue == expectedRawValue)
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.Descriptor Tests` {
        @Test
        func `zero and all ones are not valid handles`() {
            let zero = Microsoft.Windows32.Kernel.Descriptor(_rawValue: 0)
            let invalid = Microsoft.Windows32.Kernel.Descriptor.invalid
            let zeroIsValid = zero.isValid
            let invalidIsValid = invalid.isValid
            #expect(!zeroIsValid)
            #expect(!invalidIsValid)
        }

        #if !os(Windows)
            @Test
            func `compares and hashes by the raw handle`() {
                let first = Microsoft.Windows32.Kernel.Descriptor(_rawValue: 8)
                let same = Microsoft.Windows32.Kernel.Descriptor(_rawValue: 8)
                let other = Microsoft.Windows32.Kernel.Descriptor(_rawValue: 12)
                let equal = first == same
                let unequal = first == other
                let raw = first._rawValue
                #expect(equal)
                #expect(!unequal)
                #expect(raw == 8)
                var hasher = Hasher()
                first.hash(into: &hasher)
                var sameHasher = Hasher()
                same.hash(into: &sameHasher)
                #expect(hasher.finalize() == sameHasher.finalize())
            }
        #endif

    }
#endif
