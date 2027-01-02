#if Kernel && os(Windows)
    import Synchronization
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
    @testable import Microsoft_Windows_32_Kernel_Thread
    import Microsoft_Windows_32_Kernel_Time
    import Error
    import Path
    import Clock
    import CPU
    import Memory

    extension Microsoft.Windows32.Kernel.Thread {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.Unit {
        @Test
        func `Thread namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Thread.self
        }

        @Test
        func `Thread.Handle type exists`() {
            _ = Kernel.Thread.Handle.self
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.Unit {
        @Test
        func `current returns valid handle`() {
            let handle = Microsoft.Windows32.Kernel.Thread.current()
            #expect(handle.rawValue != 0)
        }

        @Test
        func `currentID returns non-zero`() {
            let id = Microsoft.Windows32.Kernel.Thread.ID.current
            #expect(id.rawValue > 0)
        }

        @Test
        func `currentID matches GetCurrentThreadId`() {
            let id = Microsoft.Windows32.Kernel.Thread.ID.current
            let win32Id = GetCurrentThreadId()
            #expect(id.rawValue == win32Id)
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.Unit {
        @Test
        func `yield completes without error`() {

            Microsoft.Windows32.Kernel.Thread.yield()
        }

        @Test
        func `yield can be called multiple times`() {
            for _ in 0..<10 {
                Microsoft.Windows32.Kernel.Thread.yield()
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.Unit {
        @Test
        func `create and join thread`() throws {
            final class Flag: Sendable { let value = Atomic(false) }
            let flag = Flag()

            let handle = try Microsoft.Windows32.Kernel.Thread.create {
                flag.value.store(true, ordering: .relaxed)
            }

            let joined = Microsoft.Windows32.Kernel.Thread.join(handle)
            Microsoft.Windows32.Kernel.Thread.close(handle)

            #expect(joined)

        }

        @Test
        func `create multiple threads`() throws {
            var handles: [Kernel.Thread.Handle] = []

            for _ in 0..<5 {
                let handle = try Microsoft.Windows32.Kernel.Thread.create {

                }
                handles.append(handle)
            }

            for handle in handles {
                _ = Microsoft.Windows32.Kernel.Thread.join(handle)
                Microsoft.Windows32.Kernel.Thread.close(handle)
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.EdgeCase {
        @Test
        func `currentID is consistent within same thread`() {
            let id1 = Microsoft.Windows32.Kernel.Thread.ID.current
            let id2 = Microsoft.Windows32.Kernel.Thread.ID.current
            #expect(id1 == id2)
        }

        @Test
        func `join with timeout returns false on timeout`() throws {

            let handle = try Microsoft.Windows32.Kernel.Thread.create {
                Sleep(5000)
            }

            let joined = Microsoft.Windows32.Kernel.Thread.join(handle, timeout: 1)
            #expect(!joined)

            _ = Microsoft.Windows32.Kernel.Thread.join(handle)
            Microsoft.Windows32.Kernel.Thread.close(handle)
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.Unit {
        @Test
        func `create with a stack size runs the body`() throws {
            final class Flag: Sendable { let value = Atomic(false) }
            let flag = Flag()

            let handle = try Microsoft.Windows32.Kernel.Thread.create(
                stack: Memory.Address.Count(UInt(1 << 20))
            ) {
                flag.value.store(true, ordering: .relaxed)
            }

            #expect(Microsoft.Windows32.Kernel.Thread.join(handle))
            Microsoft.Windows32.Kernel.Thread.close(handle)
            let ran = flag.value.load(ordering: .relaxed)
            #expect(ran)
        }

        @Test
        func `create with a stack size can use a deep stack`() throws {
            final class Sum: Sendable { let value = Atomic(0) }
            let sum = Sum()

            let handle = try Microsoft.Windows32.Kernel.Thread.create(
                stack: Memory.Address.Count(UInt(8 << 20))
            ) {
                withUnsafeTemporaryAllocation(of: UInt8.self, capacity: 4 << 20) { buffer in
                    unsafe buffer.initialize(repeating: 1)
                    sum.value.store(unsafe buffer.reduce(0) { $0 + Int($1) }, ordering: .relaxed)
                }
            }

            #expect(Microsoft.Windows32.Kernel.Thread.join(handle))
            Microsoft.Windows32.Kernel.Thread.close(handle)
            let total = sum.value.load(ordering: .relaxed)
            #expect(total == 4 << 20)
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.Unit {
        @Test
        func `description set on the current thread reads back`() throws {
            let previous = try Microsoft.Windows32.Kernel.Thread.Description.get()
            try Microsoft.Windows32.Kernel.Thread.Description.set("rule.codes worker")
            #expect(try Microsoft.Windows32.Kernel.Thread.Description.get() == "rule.codes worker")
            try Microsoft.Windows32.Kernel.Thread.Description.set(previous)
        }

        @Test
        func `description set on a created thread reads back`() throws {
            let handle = try Microsoft.Windows32.Kernel.Thread.create {
                Sleep(200)
            }

            try Microsoft.Windows32.Kernel.Thread.Description.set("spawned é", for: handle)
            let text = try Microsoft.Windows32.Kernel.Thread.Description.get(of: handle)

            _ = Microsoft.Windows32.Kernel.Thread.join(handle)
            Microsoft.Windows32.Kernel.Thread.close(handle)
            #expect(text == "spawned é")
        }

        @Test
        func `priority set on a created thread reads back`() throws {
            let handle = try Microsoft.Windows32.Kernel.Thread.create {
                Sleep(200)
            }

            try Microsoft.Windows32.Kernel.Thread.Priority.set(.low, for: handle)
            let priority = try Microsoft.Windows32.Kernel.Thread.Priority.get(of: handle)

            _ = Microsoft.Windows32.Kernel.Thread.join(handle)
            Microsoft.Windows32.Kernel.Thread.close(handle)
            #expect(priority == .low)
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.EdgeCase {
        @Test
        func `priority out of range throws a typed error`() {
            #expect(throws: Microsoft.Windows32.Kernel.Thread.Error.self) {
                try Microsoft.Windows32.Kernel.Thread.Priority.set(
                    Microsoft.Windows32.Kernel.Thread.Priority(rawValue: 100)
                )
            }
        }

        @Test
        func `a description result of the Win32 facility is its Win32 code`() {
            let refused = HRESULT(bitPattern: 0x8007_0006)

            #expect(
                Microsoft.Windows32.Kernel.Thread.Description.failure(refused)
                    == .description(Error::Error(code: .win32(6)))
            )
        }

        @Test
        func `a description result of another facility is not a Win32 code`() {
            let unspecified = HRESULT(bitPattern: 0x8000_4005)

            #expect(
                Microsoft.Windows32.Kernel.Thread.Description.failure(unspecified)
                    == .descriptionResult(unspecified)
            )
        }

        @Test
        func `description of a closed handle throws a typed error`() throws {
            let handle = try Microsoft.Windows32.Kernel.Thread.create {}
            _ = Microsoft.Windows32.Kernel.Thread.join(handle)
            Microsoft.Windows32.Kernel.Thread.close(handle)

            #expect(throws: Microsoft.Windows32.Kernel.Thread.Error.self) {
                try Microsoft.Windows32.Kernel.Thread.Description.set("gone", for: handle)
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Test.EdgeCase {
        @Test
        func `a sleep longer than one call can take goes on in the next call`() {
            let longest = Swift.Duration.milliseconds(DWORD.max - 1)

            let first = Microsoft.Windows32.Kernel.Thread.pause(within: longest + .seconds(1))
            #expect(first.milliseconds == DWORD.max - 1)
            #expect(first.rest == .seconds(1))

            let second = Microsoft.Windows32.Kernel.Thread.pause(within: first.rest)
            #expect(second.milliseconds == 1000)
            #expect(second.rest == .zero)
        }

        @Test(.bug("https://github.com/rule-codes/Issues/issues/434"))
        func `the longest duration is slept, not refused`() throws {
            let next = Microsoft.Windows32.Kernel.Thread.pause(within: .seconds(Int64.max) * 2)
            #expect(next.milliseconds == DWORD.max - 1)

            let handle = try Microsoft.Windows32.Kernel.Thread.create {
                Microsoft.Windows32.Kernel.Thread.sleep(.seconds(Int64.max) * 2)
            }
            #expect(!Microsoft.Windows32.Kernel.Thread.join(handle, timeout: 50))
            Microsoft.Windows32.Kernel.Thread.close(handle)
        }

        @Test
        func `the null handle is refused by every call, not a crash`() {
            let null = Microsoft.Windows32.Kernel.Thread.Handle(rawValue: 0)

            #expect(!null.isCurrent)
            #expect(!Microsoft.Windows32.Kernel.Thread.join(null, timeout: 0))
            Microsoft.Windows32.Kernel.Thread.close(null)
            null.detach()
            #expect(throws: Microsoft.Windows32.Kernel.Thread.Error.self) { try null.join() }
            #expect(throws: Microsoft.Windows32.Kernel.Thread.Error.self) {
                try Microsoft.Windows32.Kernel.Thread.Description.set("none", for: null)
            }
            #expect(throws: Microsoft.Windows32.Kernel.Thread.Error.self) {
                _ = try Microsoft.Windows32.Kernel.Thread.Description.get(of: null)
            }
            #expect(throws: Microsoft.Windows32.Kernel.Thread.Error.self) {
                try Microsoft.Windows32.Kernel.Thread.Priority.set(.normal, for: null)
            }
            #expect(throws: Microsoft.Windows32.Kernel.Thread.Error.self) {
                _ = try Microsoft.Windows32.Kernel.Thread.Priority.get(of: null)
            }
        }
    }
#endif
