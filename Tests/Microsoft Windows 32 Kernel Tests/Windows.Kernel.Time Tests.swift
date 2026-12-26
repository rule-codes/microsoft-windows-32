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

    extension Time::Time.Instant {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Time::Time.Instant.Test.Unit {
        @Test
        func `Time namespace exists`() {
            _ = Time::Time.Instant.self
        }
    }

    extension Time::Time.Instant.Test.Unit {
        @Test
        func `systemTime returns valid FILETIME`() {
            let ft = Time::Time.Instant.systemTime()

            #expect(ft.dwHighDateTime > 0 || ft.dwLowDateTime > 0)
        }

        @Test
        func `realtime advances in steps finer than the system tick`() {
            var smallest = Int64.max
            var last = Time::Time.Instant.realtime()
            for _ in 0..<20 {
                var now = Time::Time.Instant.realtime()
                while now.seconds == last.seconds && now.nanoseconds == last.nanoseconds {
                    now = Time::Time.Instant.realtime()
                }
                let step =
                    (now.seconds - last.seconds) * 1_000_000_000 + Int64(now.nanoseconds) - Int64(last.nanoseconds)
                smallest = Swift.min(smallest, step)
                last = now
            }

            #expect(smallest < 100_000)
        }

        @Test
        func `realtime returns reasonable value`() {
            let now = Time::Time.Instant.realtime()

            #expect(now.seconds > 1_577_836_800)
            #expect(now.nanoseconds >= 0)
            #expect(now.nanoseconds < 1_000_000_000)
        }

        @Test
        func `realtime nanosecond fraction aligned to 100-ns boundary`() {

            let now = Time::Time.Instant.realtime()
            #expect(now.nanoseconds % 100 == 0)
        }
    }

#endif
