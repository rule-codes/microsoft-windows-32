#if Kernel
    import Microsoft_Windows_32_Kernel
    import Testing

    @Suite struct `Windows.Kernel.Lock+syscall Tests` {
        @Test
        func `a reversed range is refused on every platform`() throws {
            let descriptor = Microsoft.Windows32.Kernel.Descriptor.invalid
            let reversed = Microsoft.Windows32.Kernel.Lock.Range.bytes(start: .init(4), end: .init(1))
            let refusal = Microsoft.Windows32.Kernel.Lock.Error.invalidRange(start: 4, end: 1)
            do throws(Microsoft.Windows32.Kernel.Lock.Error) {
                try Microsoft.Windows32.Kernel.Lock.lock(descriptor, range: reversed, kind: .shared)
                Issue.record("lock accepted a reversed range")
            } catch {
                #expect(error == refusal)
            }
            do throws(Microsoft.Windows32.Kernel.Lock.Error) {
                try Microsoft.Windows32.Kernel.Lock.unlock(descriptor, range: reversed)
                Issue.record("unlock accepted a reversed range")
            } catch {
                #expect(error == refusal)
            }
            do throws(Microsoft.Windows32.Kernel.Lock.Error) {
                try Microsoft.Windows32.Kernel.Lock.Immediate.lock(descriptor, range: reversed, kind: .shared)
                Issue.record("an immediate lock accepted a reversed range")
            } catch {
                #expect(error == refusal)
            }
        }

        @Test
        func `an empty range locks nothing and succeeds`() throws {
            let descriptor = Microsoft.Windows32.Kernel.Descriptor.invalid
            let empty = Microsoft.Windows32.Kernel.Lock.Range.bytes(start: .init(4), end: .init(4))
            try Microsoft.Windows32.Kernel.Lock.lock(descriptor, range: empty, kind: .exclusive)
            try Microsoft.Windows32.Kernel.Lock.unlock(descriptor, range: empty)
        }

    }
#endif
