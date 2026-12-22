#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Lock.Error Tests` {
        @Test
        func `describes each case`() {
            #expect(Microsoft.Windows32.Kernel.Lock.Error.contention.description == "lock contention")
            #expect(Microsoft.Windows32.Kernel.Lock.Error.deadlock.description == "deadlock detected")
            #expect(Microsoft.Windows32.Kernel.Lock.Error.unavailable.description == "no locks available")
            #expect(Microsoft.Windows32.Kernel.Lock.Error.timedOut.description == "lock acquisition timed out")
            #expect(Microsoft.Windows32.Kernel.Lock.Error.interrupted.description == "lock wait interrupted")
            #expect(Microsoft.Windows32.Kernel.Lock.Error.invalidRange(start: 4, end: 1).description == "invalid lock range: start 4, end 1")
            #expect(Microsoft.Windows32.Kernel.Lock.Error.platform(code: .win32(5)).description == "platform error win32(5)")
        }

    }
#endif
