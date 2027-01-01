#if StandardLibraryExtensions && IO && os(Windows)
    import WinSDK
    import Standard_Library_Extensions_Test_Support
    import Testing
    import Error
    import IETF_RFC_768

    @testable import Microsoft_Windows_32_Kernel
    @testable import Microsoft_Windows_32_Kernel_IO
    import Microsoft_Windows_32_Kernel_Socket

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped.Test {
        @Suite(.serialized) struct Status {}
    }

    extension Microsoft.Windows32.Kernel.IO.Completion.Port.Overlapped.Test.Status {
        typealias Socket = Microsoft.Windows32.Kernel.Socket
        typealias Port = Microsoft.Windows32.Kernel.IO.Completion.Port

        @Test
        func `a fresh overlapped reads as succeeded`() {
            let overlapped = Port.Overlapped()
            #expect(overlapped.status == .ok)
        }

        @Test
        func `a cancelled status reads as the Win32 error operation aborted`() {
            var overlapped = Port.Overlapped()
            unsafe overlapped.raw.Internal = 0xC000_0120
            #expect(overlapped.status == .platform(Error::Error(code: .win32(995))))
        }

        @Test(.hang)
        func `a cancelled receive on a socket ends with operation aborted through a batch dequeue`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }

            let port = try Port.create()
            let socket = try Socket.Overlapped.create(family: .inet, type: .datagram, protocol: .udp)
            try Socket.bind(socket, address: .loopback())
            try Socket.Overlapped.associate(socket, port: port, key: 7)

            let overlapped = UnsafeMutablePointer<Port.Overlapped>.allocate(capacity: 1)
            unsafe overlapped.initialize(to: Port.Overlapped())
            defer { unsafe overlapped.deallocate() }

            var received = [UInt8](repeating: 0, count: 8)
            try received.withUnsafeMutableBytes { into in
                let started = try unsafe Socket.Overlapped.receive(socket, into: into, overlapped: overlapped)
                #expect(started == .pending)

                unsafe Socket.Overlapped.cancel(Socket.Overlapped.Handle(socket), overlapped: overlapped)()

                let entries = UnsafeMutableBufferPointer<Port.Entry>.allocate(capacity: 4)
                unsafe entries.initialize(repeating: Port.Entry())
                defer { unsafe entries.deallocate() }

                let count = try unsafe Port.Dequeue.batch(port._rawValue, entries: entries, timeout: 5000)
                #expect(count == 1)
                #expect(unsafe entries[0].key == 7)
                let ended = unsafe entries[0].overlapped
                #expect(unsafe ended == overlapped)
                #expect(unsafe overlapped.pointee.status == .platform(Error::Error(code: .win32(995))))
            }
        }

        @Test
        func `the loopback address is IPv4`() {
            #expect(Socket.Address.Storage.loopback(port: 80).family == .inet)
        }
    }
#endif
