#if File
    import Testing

    import Microsoft_Windows_32_Kernel_Process

    enum `Windows.Kernel.Process.ID Tests` {}

    extension `Windows.Kernel.Process.ID Tests` {
        @Suite
        struct `Process.ID description` {

            @Test(arguments: [Int32(0), 1, 42, 32767, Int32.max])
            func `is the bare number`(rawValue: Int32) {
                let id = Microsoft.Windows32.Kernel.Process.ID(rawValue)
                #expect(id.description == "\(rawValue)")
            }

            @Test
            func `interpolates into a file name without a colon`() {
                let id = Microsoft.Windows32.Kernel.Process.ID(1234)
                let name = ".data.bin.atomic.\(id).token.tmp"
                #expect(name == ".data.bin.atomic.1234.token.tmp")
                #expect(!name.contains(":"))
            }
        }
    }
#endif

#if File
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Process
    import Testing

    extension `Windows.Kernel.Process.ID Tests` {
        @Suite struct Portable {
            @Test
            func `every initializer keeps the value and describes it`() {
                #expect(Microsoft.Windows32.Kernel.Process.ID(rawValue: 7) == Microsoft.Windows32.Kernel.Process.ID(7))
                #expect(Microsoft.Windows32.Kernel.Process.ID(7).description == "7")
            }

        }
    }
#endif
