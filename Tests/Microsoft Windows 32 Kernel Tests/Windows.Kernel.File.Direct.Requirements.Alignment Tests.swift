#if Kernel
    import Microsoft_Windows_32_Kernel
    import Memory
    import Testing

    @Suite struct `Windows.Kernel.File.Direct.Requirements.Alignment Tests` {
        @Test
        func `a uniform alignment sets all three`() {
            let uniform = Microsoft.Windows32.Kernel.File.Direct.Requirements.Alignment(uniform: .`512`)
            let each = Microsoft.Windows32.Kernel.File.Direct.Requirements.Alignment(bufferAlignment: .`512`, offsetAlignment: .`512`, lengthMultiple: .`512`)
            #expect(uniform == each)
        }

    }
#endif
