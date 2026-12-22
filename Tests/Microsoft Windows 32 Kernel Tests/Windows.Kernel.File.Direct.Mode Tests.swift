#if Kernel
    import Microsoft_Windows_32_Kernel
    import Memory
    import Testing

    @Suite struct `Windows.Kernel.File.Direct.Mode Tests` {
        @Test
        func `resolves by what the requirements say`() throws {
            let known = Microsoft.Windows32.Kernel.File.Direct.Requirements.known(.init(uniform: .`512`))
            let unknown = Microsoft.Windows32.Kernel.File.Direct.Requirements.unknown(reason: .platformUnsupported)
            #expect(try Microsoft.Windows32.Kernel.File.Direct.Mode.buffered.resolve(given: unknown) == .buffered)
            #expect(try Microsoft.Windows32.Kernel.File.Direct.Mode.uncached.resolve(given: unknown) == .buffered)
            #expect(try Microsoft.Windows32.Kernel.File.Direct.Mode.direct.resolve(given: known) == .direct)
            #expect(try Microsoft.Windows32.Kernel.File.Direct.Mode.auto(policy: .errorOnViolation).resolve(given: known) == .direct)
            #expect(try Microsoft.Windows32.Kernel.File.Direct.Mode.auto(policy: .fallbackToBuffered).resolve(given: unknown) == .buffered)
            #expect(throws: Microsoft.Windows32.Kernel.File.Direct.Error.notSupported) { try Microsoft.Windows32.Kernel.File.Direct.Mode.direct.resolve(given: unknown) }
            #expect(throws: Microsoft.Windows32.Kernel.File.Direct.Error.notSupported) {
                try Microsoft.Windows32.Kernel.File.Direct.Mode.auto(policy: .errorOnViolation).resolve(given: unknown)
            }
        }

    }
#endif
