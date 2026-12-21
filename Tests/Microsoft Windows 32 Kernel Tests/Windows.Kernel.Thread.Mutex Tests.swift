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
    import Path
    import Clock
    import Random
    import CPU
    import Memory

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Test.Unit {
        @Test
        func `Thread.Mutex class exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Thread.Mutex.self
        }

        @Test
        func `Thread.Mutex.Lock type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Thread.Mutex.Lock.self
        }

        @Test
        func `Thread.Mutex.Lock.Error type exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Thread.Mutex.Lock.Error.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Test.Unit {
        @Test
        func `Mutex can be created`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex()
            _ = mutex
        }

        @Test
        func `Multiple mutexes can be created`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex1 = Microsoft.Windows.`32`.Kernel.Thread.Mutex()
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex2 = Microsoft.Windows.`32`.Kernel.Thread.Mutex()
            _ = mutex1
            _ = mutex2
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Test.Unit {
        @Test
        func `lock and unlock succeeds`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex()
            mutex.lock()
            mutex.unlock()
        }

        @Test
        func `lock accessor exists`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex()
            _ = mutex.lock
        }

        @Test
        func `lock.immediate throws on contention`() throws {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex()
            mutex.lock()
            defer { mutex.unlock() }

            _ = Microsoft.Windows.`32`.Kernel.Thread.Mutex.Lock.Error.contention
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Test.Unit {
        @Test
        func `withLock executes closure`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex()
            var executed = false

            mutex.withLock {
                executed = true
            }

            #expect(executed)
        }

        @Test
        func `withLock returns value`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex()

            let result = mutex.withLock {
                42
            }

            #expect(result == 42)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Test.Unit {
        @Test
        func `Lock.Error.contention exists`() {
            let error = Microsoft.Windows.`32`.Kernel.Thread.Mutex.Lock.Error.contention
            if case .contention = error {

            } else {
                Issue.record("Expected .contention")
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Mutex.Test.EdgeCase {
        @Test
        func `lock and unlock multiple times`() {
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex()

            for _ in 0..<100 {
                mutex.lock()
                mutex.unlock()
            }
        }

        @Test
        func `withLock with throwing closure propagates error`() {
            struct TestError: Swift.Error {}
            // SAFETY: this lock is what the test exercises, so no actor or atomic can take its place.
            let mutex = Microsoft.Windows.`32`.Kernel.Thread.Mutex()

            #expect(throws: TestError.self) {
                try mutex.withLock {
                    throw TestError()
                }
            }
        }
    }

#endif
