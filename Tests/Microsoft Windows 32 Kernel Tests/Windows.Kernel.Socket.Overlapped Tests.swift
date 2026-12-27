#if StandardLibraryExtensions && IO && os(Windows)
    import WinSDK
    import Error
    import Testing

    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_IO
    @testable import Microsoft_Windows_32_Kernel_Socket

    extension Microsoft.Windows32.Kernel.Socket.Overlapped {
        enum Test {
            @Suite(.serialized) struct Integration {}
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Overlapped.Test {
        typealias Socket = Microsoft.Windows32.Kernel.Socket
        typealias Port = Microsoft.Windows32.Kernel.IO.Completion.Port

        static func loopback(port: UInt16 = 0) -> Socket.Address.Storage {
            var address = Socket.Address.Storage()
            unsafe address.withUnsafeMutableAddress { pointer, length in
                unsafe pointer.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { inet in
                    unsafe inet.pointee.sin_family = ADDRESS_FAMILY(AF_INET)
                    unsafe inet.pointee.sin_port = port.bigEndian
                    unsafe inet.pointee.sin_addr.S_un.S_addr = Socket.htonl(0x7F00_0001)
                }
                unsafe length.pointee = Int32(MemoryLayout<sockaddr_in>.size)
            }
            return address
        }

        static func dequeue(
            _ port: borrowing Microsoft.Windows32.Kernel.Descriptor,
            count: Int
        ) throws -> [Port.Key: UInt32] {
            var completed: [Port.Key: UInt32] = [:]
            for _ in 0..<count {
                let item = try Port.Dequeue.single(port, timeout: 5000)
                #expect(item.status == .ok)
                completed[item.key] = item.bytes
            }
            return completed
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Overlapped.Test.Integration {
        typealias Socket = Microsoft.Windows32.Kernel.Socket
        typealias Port = Microsoft.Windows32.Kernel.IO.Completion.Port
        typealias Test = Microsoft.Windows32.Kernel.Socket.Overlapped.Test

        @Test(.timeLimit(.minutes(1)))
        func `accept, connect, send and receive complete through a port`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }

            let port = try Port.create()
            let listener = try Socket.Overlapped.create(family: .inet, type: .stream, protocol: .tcp)
            try Socket.bind(listener, address: Test.loopback())
            try Socket.listen(listener, backlog: .small)
            let bound = try Socket.localAddress(listener)
            try Socket.Overlapped.associate(listener, port: port, key: 1)

            let accepted = try Socket.Overlapped.create(family: .inet, type: .stream, protocol: .tcp)
            try Socket.Overlapped.associate(accepted, port: port, key: 2)

            let client = try Socket.Overlapped.create(family: .inet, type: .stream, protocol: .tcp)
            try Socket.bind(client, address: Test.loopback())
            try Socket.Overlapped.associate(client, port: port, key: 3)

            let functions = try Socket.Overlapped.Extension.load(listener)

            let buffer = UnsafeMutableRawBufferPointer.allocate(
                byteCount: Socket.Overlapped.Accept.reserved,
                alignment: 16
            )
            defer { unsafe buffer.deallocate() }
            let overlapped = UnsafeMutablePointer<Port.Overlapped>.allocate(capacity: 4)
            unsafe overlapped.initialize(repeating: Port.Overlapped(), count: 4)
            defer { unsafe overlapped.deallocate() }

            let accepting = try unsafe functions.accept(
                listener,
                accepted,
                into: buffer,
                overlapped: overlapped
            )
            #expect(accepting == .pending)

            _ = try unsafe functions.connect(client, to: bound, overlapped: overlapped + 1)

            let connected = try Test.dequeue(port, count: 2)
            #expect(Set(connected.keys) == [1, 3])

            try Socket.Overlapped.Accept.finish(accepted, listener: listener)
            try Socket.Overlapped.Connect.finish(client)

            let addresses = unsafe functions.addresses(in: buffer)
            #expect(addresses.local.family == .inet)
            #expect(addresses.remote.family == .inet)

            let message: [UInt8] = [0x70, 0x69, 0x6E, 0x67]
            var received = [UInt8](repeating: 0, count: 16)

            try received.withUnsafeMutableBytes { into in
                _ = try unsafe Socket.Overlapped.receive(accepted, into: into, overlapped: overlapped + 2)
                try message.withUnsafeBytes { from in
                    _ = try unsafe Socket.Overlapped.send(client, from: from, overlapped: overlapped + 3)
                    let transferred = try Test.dequeue(port, count: 2)
                    #expect(transferred[3] == 4)
                    #expect(transferred[2] == 4)
                }
            }
            #expect(Array(received.prefix(4)) == message)
        }

        @Test(.timeLimit(.minutes(1)))
        func `datagram send and receive complete through a port with addresses`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }

            let port = try Port.create()
            let receiver = try Socket.Overlapped.create(family: .inet, type: .datagram, protocol: .udp)
            try Socket.bind(receiver, address: Test.loopback())
            let target = try Socket.localAddress(receiver)
            try Socket.Overlapped.associate(receiver, port: port, key: 1)

            let sender = try Socket.Overlapped.create(family: .inet, type: .datagram, protocol: .udp)
            try Socket.bind(sender, address: Test.loopback())
            let source = try Socket.localAddress(sender)
            try Socket.Overlapped.associate(sender, port: port, key: 2)

            let overlapped = UnsafeMutablePointer<Port.Overlapped>.allocate(capacity: 2)
            unsafe overlapped.initialize(repeating: Port.Overlapped(), count: 2)
            defer { unsafe overlapped.deallocate() }
            let address = UnsafeMutablePointer<Socket.Address.Storage>.allocate(capacity: 1)
            unsafe address.initialize(to: Socket.Address.Storage())
            defer { unsafe address.deallocate() }

            let message: [UInt8] = [1, 2, 3]
            var received = [UInt8](repeating: 0, count: 8)

            try received.withUnsafeMutableBytes { into in
                _ = try unsafe Socket.Overlapped.receive(
                    receiver,
                    into: into,
                    from: address,
                    overlapped: overlapped
                )
                try message.withUnsafeBytes { from in
                    _ = try unsafe Socket.Overlapped.send(
                        sender,
                        from: from,
                        to: target,
                        overlapped: overlapped + 1
                    )
                    let transferred = try Test.dequeue(port, count: 2)
                    #expect(transferred[1] == 3)
                    #expect(transferred[2] == 3)
                }
            }
            #expect(Array(received.prefix(3)) == message)
            #expect(unsafe address.pointee.family == .inet)
            #expect(unsafe address.pointee.length == source.length)
        }

        @Test(.timeLimit(.minutes(1)))
        func `skip the port on success`() throws {
            try Socket.startup()
            defer { Socket.cleanup() }

            let socket = try Socket.Overlapped.create(family: .inet, type: .stream, protocol: .tcp)
            try Socket.Overlapped.notify(socket, skip: [.skipPortOnSuccess, .skipEventOnHandle])
        }

        @Test(.timeLimit(.minutes(1)))
        func `an overlapped buffer of 4 GiB is handed over, and the error is Winsock's`() throws {
            try Socket.startup()
            let reserved = try Reserved(count: 1 << 32)
            let buffer = unsafe reserved.bytes
            let overlapped = UnsafeMutablePointer<Port.Overlapped>.allocate(capacity: 1)
            unsafe overlapped.initialize(to: Port.Overlapped())
            defer { unsafe overlapped.deallocate() }
            let address = UnsafeMutablePointer<Socket.Address.Storage>.allocate(capacity: 1)
            unsafe address.initialize(to: Socket.Address.Storage())
            defer { unsafe address.deallocate() }

            let sent = #expect(throws: Socket.Error.self) {
                _ = try unsafe Socket.Overlapped.send(.invalid, from: UnsafeRawBufferPointer(buffer), overlapped: overlapped)
            }
            #expect(sent?.code == .win32(DWORD(WSAENOTSOCK)))
            let addressed = #expect(throws: Socket.Error.self) {
                _ = try unsafe Socket.Overlapped.send(
                    .invalid,
                    from: UnsafeRawBufferPointer(buffer),
                    to: .loopback(),
                    overlapped: overlapped
                )
            }
            #expect(addressed?.code == .win32(DWORD(WSAENOTSOCK)))
            let received = #expect(throws: Socket.Error.self) {
                _ = try unsafe Socket.Overlapped.receive(.invalid, into: buffer, overlapped: overlapped)
            }
            #expect(received?.code == .win32(DWORD(WSAENOTSOCK)))
            let named = #expect(throws: Socket.Error.self) {
                _ = try unsafe Socket.Overlapped.receive(.invalid, into: buffer, from: address, overlapped: overlapped)
            }
            #expect(named?.code == .win32(DWORD(WSAENOTSOCK)))
        }

        @Test(.timeLimit(.minutes(1)))
        func `an accept buffer without room for the addresses is an error, and holds no address`() throws {
            try Socket.startup()
            let listener = try Socket.Overlapped.create(family: .inet, type: .stream, protocol: .tcp)
            let functions = try Socket.Overlapped.Extension.load(listener)
            let overlapped = UnsafeMutablePointer<Port.Overlapped>.allocate(capacity: 1)
            unsafe overlapped.initialize(to: Port.Overlapped())
            defer { unsafe overlapped.deallocate() }
            let small = UnsafeMutableRawBufferPointer.allocate(
                byteCount: Socket.Overlapped.Accept.reserved - 1,
                alignment: 16
            )
            defer { unsafe small.deallocate() }

            for unsafe buffer in unsafe [small, UnsafeMutableRawBufferPointer(start: nil, count: 0)] {
                let refused = #expect(throws: Socket.Error.self) {
                    _ = try unsafe functions.accept(listener, .invalid, into: buffer, overlapped: overlapped)
                }
                #expect(refused?.code == .win32(DWORD(WSAEFAULT)))
                let addresses = unsafe functions.addresses(in: buffer)
                #expect(addresses.local.family == .unspec && addresses.local.length == 0)
                #expect(addresses.remote.family == .unspec && addresses.remote.length == 0)
            }

            let large = try Reserved(count: Socket.Overlapped.Accept.reserved + 1 << 32)
            let buffer = unsafe large.bytes
            #expect(throws: Socket.Error.self) {
                _ = try unsafe functions.accept(.invalid, .invalid, into: buffer, overlapped: overlapped)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `an error code with its highest bit set is reported as it is`() {
            let error = #expect(throws: Socket.Error.self) {
                SetLastError(0x8009_0301)
                _ = try Socket.Overlapped.result(success: false, bytes: 0)
            }
            #expect(error?.code == .win32(0x8009_0301))
        }
    }

#endif
