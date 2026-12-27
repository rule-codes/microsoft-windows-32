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

    extension Kernel.IO.Completion.Port.Dequeue {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Kernel.IO.Completion.Port.Dequeue.Test.Unit {
        @Test
        func `Dequeue namespace exists`() {
            _ = Kernel.IO.Completion.Port.Dequeue.self
        }

        @Test
        func `Dequeue is an enum`() {
            let _: Kernel.IO.Completion.Port.Dequeue.Type = Kernel.IO.Completion.Port.Dequeue.self
        }

        @Test
        func `Status type exists with ok and platform cases`() {
            let ok: Kernel.IO.Completion.Port.Dequeue.Status = .ok
            let error: Kernel.IO.Completion.Port.Dequeue.Status = .platform(
                Error::Error(code: .win32(0))
            )

            #expect(ok == .ok)
            #expect(error != .ok)
        }

        @Test
        func `Item type exists with expected properties`() {
            let ov = UnsafeMutablePointer<Kernel.IO.Completion.Port.Overlapped>.allocate(
                capacity: 1
            )
            unsafe ov.initialize(to: .init())
            defer {
                unsafe ov.deinitialize(count: 1)
                unsafe ov.deallocate()
            }

            let item = unsafe Kernel.IO.Completion.Port.Dequeue.Item(
                bytes: 42,
                key: .init(rawValue: 0xBEEF),
                overlapped: ov,
                status: .ok
            )

            #expect(item.bytes == 42)
            #expect(item.key == .init(rawValue: 0xBEEF))
            unsafe #expect(item.overlapped != nil)
            #expect(unsafe item.overlapped == ov)
            #expect(item.status == .ok)
        }

        @Test
        func `Item can have nil overlapped`() {
            let item = unsafe Kernel.IO.Completion.Port.Dequeue.Item(
                bytes: 0,
                key: .init(rawValue: 0),
                overlapped: nil,
                status: .ok
            )

            #expect(unsafe item.overlapped == nil)
            #expect(item.status == .ok)
        }

        @Test
        func `Item with platform error status`() {
            let ov = UnsafeMutablePointer<Kernel.IO.Completion.Port.Overlapped>.allocate(
                capacity: 1
            )
            unsafe ov.initialize(to: .init())
            defer {
                unsafe ov.deinitialize(count: 1)
                unsafe ov.deallocate()
            }

            let item = unsafe Kernel.IO.Completion.Port.Dequeue.Item(
                bytes: 0,
                key: .init(rawValue: 0),
                overlapped: ov,
                status: .platform(Error::Error(code: .win32(5)))
            )

            if case .platform(let error) = item.status {
                #expect(error.code == .win32(5))
            } else {
                #expect(Bool(false), "Expected platform error status")
            }
        }

        @Test
        func `single throws .timeout on timeout`() throws {
            let port = try Kernel.IO.Completion.Port.create()

            do {
                _ = try Kernel.IO.Completion.Port.Dequeue.single(port, timeout: 0)
                #expect(Bool(false), "Expected .timeout")
            } catch let e {
                #expect(e == .timeout)
            }
        }

        @Test
        func `single returns .ok for posted completion with overlapped`() throws {
            let port = try Kernel.IO.Completion.Port.create()

            let ov = UnsafeMutablePointer<Kernel.IO.Completion.Port.Overlapped>.allocate(
                capacity: 1
            )
            unsafe ov.initialize(to: .init())
            defer {
                unsafe ov.deinitialize(count: 1)
                unsafe ov.deallocate()
            }

            try unsafe Kernel.IO.Completion.Port.post(
                port,
                bytes: 7,
                key: .init(rawValue: 1),
                overlapped: UnsafeMutableRawPointer(ov).assumingMemoryBound(to: OVERLAPPED.self)
            )

            let item = try Kernel.IO.Completion.Port.Dequeue.single(port, timeout: 1_000)
            #expect(item.bytes == 7)
            #expect(item.key == .init(rawValue: 1))
            #expect(unsafe item.overlapped == ov)
            #expect(item.status == .ok)
        }

        @Test
        func `single returns .ok for posted completion without overlapped`() throws {
            let port = try Kernel.IO.Completion.Port.create()

            unsafe try Kernel.IO.Completion.Port.post(port, bytes: 42, key: .init(rawValue: 123))

            let item = try Kernel.IO.Completion.Port.Dequeue.single(port, timeout: 1_000)
            #expect(item.bytes == 42)
            #expect(item.key == .init(rawValue: 123))
            #expect(unsafe item.overlapped == nil)
            #expect(item.status == .ok)
        }

        @Test
        func `a descriptor without a handle is an error of Windows`() {
            let none = Kernel.Descriptor(_rawValue: 0)
            #expect(throws: Kernel.IO.Completion.Port.Error.dequeue(.win32(DWORD(ERROR_INVALID_HANDLE)))) {
                _ = try Kernel.IO.Completion.Port.Dequeue.single(none, timeout: 0)
            }
        }

        @Test
        func `more entries than Windows counts are handed over, and the error is Windows'`() throws {
            let count = 1 << 32
            let reserved = try Reserved(count: count * MemoryLayout<Kernel.IO.Completion.Port.Entry>.stride)
            let entries = unsafe reserved.bytes.bindMemory(to: Kernel.IO.Completion.Port.Entry.self)
            #expect(unsafe entries.count == count)
            #expect(throws: Kernel.IO.Completion.Port.Error.self) {
                _ = try unsafe Kernel.IO.Completion.Port.Dequeue.batch(Kernel.Descriptor(_rawValue: 0), entries: entries, timeout: 0)
            }
        }
    }

#endif
