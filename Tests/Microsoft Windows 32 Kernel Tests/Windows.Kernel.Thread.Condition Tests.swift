#if Clock && os(Windows)
    import Testing

    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Clock
    import Microsoft_Windows_32_Kernel_Thread
    import Clock

    @Suite struct `Windows.Kernel.Thread.Condition Tests` {
        @Test(arguments: [Swift.Duration.microseconds(500), .microseconds(1_900), .microseconds(20_900)])
        func `a wait answers false only once its timeout has passed`(timeout: Swift.Duration) {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows32.Kernel.Thread.Mutex()
            // SAFETY: this condition is what the test exercises, so no actor or atomic can take its place.
            let condition = Microsoft.Windows32.Kernel.Thread.Condition()

            mutex.lock()
            defer { mutex.unlock() }
            let start = Clock.Continuous.now
            let woken = condition.wait(mutex: mutex, timeout: timeout)
            let elapsed = Clock.Continuous.now.offset - start.offset

            #expect(woken || elapsed >= timeout)
        }

        @Test
        func `the most negative timeout has passed at once`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows32.Kernel.Thread.Mutex()
            // SAFETY: this condition is what the test exercises, so no actor or atomic can take its place.
            let condition = Microsoft.Windows32.Kernel.Thread.Condition()

            mutex.lock()
            defer { mutex.unlock() }
            #expect(!condition.wait(mutex: mutex, timeout: Swift.Duration(attoseconds: .min)))
        }

        @Test
        func `the longest timeout waits for the signal`() throws {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows32.Kernel.Thread.Mutex()
            // SAFETY: this condition is what the test exercises, so no actor or atomic can take its place.
            let condition = Microsoft.Windows32.Kernel.Thread.Condition()

            mutex.lock()
            let waker = try Microsoft.Windows32.Kernel.Thread.create {
                mutex.withLock { condition.broadcast() }
            }
            let woken = condition.wait(mutex: mutex, timeout: Swift.Duration(attoseconds: .max))
            mutex.unlock()

            #expect(woken)
            #expect(Microsoft.Windows32.Kernel.Thread.join(waker))
            Microsoft.Windows32.Kernel.Thread.close(waker)
        }
    }
#endif
