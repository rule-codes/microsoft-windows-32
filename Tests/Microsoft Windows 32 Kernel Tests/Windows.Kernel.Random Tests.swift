#if Kernel && os(Windows)
    import WinSDK
    import Testing
    import Standard_Library_Extensions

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

    extension Microsoft.Windows32.Kernel.Random {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Random.Test.Unit {
        @Test
        func `Random namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Random.self
        }
    }

    extension Microsoft.Windows32.Kernel.Random.Test.Unit {
        @Test
        func `bCryptGenRandom fills buffer without throwing`() throws(Random.Error) {
            var buffer: (UInt64, UInt64, UInt64, UInt64) = (0, 0, 0, 0)
            try withUnsafeMutableBytes(of: &buffer) { raw throws(Random.Error) in
                var bytes = unsafe MutableRawSpan(_unsafeBytes: raw)
                try Microsoft.Windows32.Kernel.Random.bCryptGenRandom(&bytes)
            }
        }

        @Test
        func `bCryptGenRandom produces non-zero bytes`() throws(Random.Error) {
            var buffer: (UInt64, UInt64, UInt64, UInt64) = (0, 0, 0, 0)
            try withUnsafeMutableBytes(of: &buffer) { raw throws(Random.Error) in
                var bytes = unsafe MutableRawSpan(_unsafeBytes: raw)
                try Microsoft.Windows32.Kernel.Random.bCryptGenRandom(&bytes)
            }

            #expect(buffer != (0, 0, 0, 0))
        }

        @Test
        func `bCryptGenRandom with empty buffer is a no-op`() throws(Random.Error) {
            var buffer: [UInt8] = []
            var span = buffer.mutableSpan
            var bytes = span.mutableBytes
            try Microsoft.Windows32.Kernel.Random.bCryptGenRandom(&bytes)
        }
    }

    extension Microsoft.Windows32.Kernel.Random.Test.Unit {
        @Test
        func `uint64 returns value`() {
            let value = Microsoft.Windows32.Kernel.Random.uint64()
            #expect(value != nil)
        }

        @Test
        func `uint32 returns value`() {
            let value = Microsoft.Windows32.Kernel.Random.uint32()
            #expect(value != nil)
        }

        @Test
        func `uint64 produces different values`() {
            var values: Set<UInt64> = []
            for _ in 0..<10 {
                if let v = Microsoft.Windows32.Kernel.Random.uint64() {
                    values.insert(v)
                }
            }

            #expect(values.count >= 9)
        }

        @Test
        func `uint32 produces different values`() {
            var values: Set<UInt32> = []
            for _ in 0..<10 {
                if let v = Microsoft.Windows32.Kernel.Random.uint32() {
                    values.insert(v)
                }
            }
            #expect(values.count >= 9)
        }
    }

    extension Microsoft.Windows32.Kernel.Random.Test.EdgeCase {
        @Test
        func `bCryptGenRandom fills a one-megabyte buffer`() throws(Random.Error) {
            var buffer = [UInt8](repeating: 0, count: 1024 * 1024)
            var span = buffer.mutableSpan
            var bytes = span.mutableBytes
            try Microsoft.Windows32.Kernel.Random.bCryptGenRandom(&bytes)
        }

        @Test
        func `successive bCryptGenRandom calls produce different bytes`() throws(Random.Error) {
            var first: (UInt64, UInt64, UInt64, UInt64) = (0, 0, 0, 0)
            var second: (UInt64, UInt64, UInt64, UInt64) = (0, 0, 0, 0)

            try withUnsafeMutableBytes(of: &first) { raw throws(Random.Error) in
                var bytes = unsafe MutableRawSpan(_unsafeBytes: raw)
                try Microsoft.Windows32.Kernel.Random.bCryptGenRandom(&bytes)
            }
            try withUnsafeMutableBytes(of: &second) { raw throws(Random.Error) in
                var bytes = unsafe MutableRawSpan(_unsafeBytes: raw)
                try Microsoft.Windows32.Kernel.Random.bCryptGenRandom(&bytes)
            }

            #expect(first != second)
        }
    }

    #if File
        extension Microsoft.Windows32.Kernel.Random.Test.Integration {

            @Test(.timeLimit(.minutes(2)))
            func `a buffer of more than 4 GiB is filled to its end`() throws {
                let made = Room(committed: true, count: 4_294_967_296 + 32)
                guard let room = made else {
                    Issue.record("Could not take memory: \(GetLastError())")
                    return
                }
                var bytes = unsafe MutableRawSpan(_unsafeBytes: room.bytes)
                try Microsoft.Windows32.Kernel.Random.bCryptGenRandom(&bytes)
                #expect(unsafe room.bytes.prefix(32).contains { $0 != 0 })
                #expect(unsafe room.bytes.suffix(32).contains { $0 != 0 })
            }
        }
    #endif

#endif
