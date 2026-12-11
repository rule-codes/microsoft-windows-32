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

    extension Microsoft.Windows.`32`.Kernel.Thread {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Test.Unit {
        @Test
        func `Thread namespace exists`() {
            _ = Microsoft.Windows.`32`.Kernel.Thread.self
        }

        @Test
        func `Thread.Handle type exists`() {
            _ = Kernel.Thread.Handle.self
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Test.Unit {
        @Test
        func `current returns valid handle`() {
            let handle = Microsoft.Windows.`32`.Kernel.Thread.current()
            #expect(handle.rawValue != 0)
        }

        @Test
        func `currentID returns non-zero`() {
            let id = Microsoft.Windows.`32`.Kernel.Thread.ID.current
            #expect(id.rawValue > 0)
        }

        @Test
        func `currentID matches GetCurrentThreadId`() {
            let id = Microsoft.Windows.`32`.Kernel.Thread.ID.current
            let win32Id = GetCurrentThreadId()
            #expect(id.rawValue == win32Id)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Test.Unit {
        @Test
        func `yield completes without error`() {

            Microsoft.Windows.`32`.Kernel.Thread.yield()
        }

        @Test
        func `yield can be called multiple times`() {
            for _ in 0..<10 {
                Microsoft.Windows.`32`.Kernel.Thread.yield()
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Test.Unit {
        @Test
        func `create and join thread`() throws {
            final class Flag: @unchecked Sendable { var value = false }
            let flag = Flag()

            let handle = try Microsoft.Windows.`32`.Kernel.Thread.create {
                flag.value = true
            }

            let joined = Microsoft.Windows.`32`.Kernel.Thread.join(handle)
            Microsoft.Windows.`32`.Kernel.Thread.close(handle)

            #expect(joined)

        }

        @Test
        func `create multiple threads`() throws {
            var handles: [Kernel.Thread.Handle] = []

            for _ in 0..<5 {
                let handle = try Microsoft.Windows.`32`.Kernel.Thread.create {

                }
                handles.append(handle)
            }

            for handle in handles {
                _ = Microsoft.Windows.`32`.Kernel.Thread.join(handle)
                Microsoft.Windows.`32`.Kernel.Thread.close(handle)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Thread.Test.EdgeCase {
        @Test
        func `currentID is consistent within same thread`() {
            let id1 = Microsoft.Windows.`32`.Kernel.Thread.ID.current
            let id2 = Microsoft.Windows.`32`.Kernel.Thread.ID.current
            #expect(id1 == id2)
        }

        @Test
        func `join with timeout returns false on timeout`() throws {

            let handle = try Microsoft.Windows.`32`.Kernel.Thread.create {
                Sleep(5000)
            }

            let joined = Microsoft.Windows.`32`.Kernel.Thread.join(handle, timeout: 1)
            #expect(!joined)

            _ = Microsoft.Windows.`32`.Kernel.Thread.join(handle)
            Microsoft.Windows.`32`.Kernel.Thread.close(handle)
        }
    }

#endif
