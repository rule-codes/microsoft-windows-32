#if StandardLibraryExtensions && os(Windows)
    import Byte
    import Error
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Socket
    import Testing

    @Suite(.timeLimit(.minutes(1)))
    struct `Windows.Kernel.Socket.Datagram Tests` {
        typealias Socket = Microsoft.Windows32.Kernel.Socket

        static func bound(_ kind: Socket.Kind) throws -> Socket.Descriptor {
            try Socket.startup()
            let socket = try Socket.create(family: .inet, type: kind)
            try Socket.bind(socket, address: Socket.Address.IPv4.loopback(port: 0).storage)
            return socket
        }

        static func bytes(_ numbers: ClosedRange<UInt8>) -> [Byte] { numbers.map { Byte(bitPattern: $0) } }

        @Test
        func `an IPv4 address comes back from its storage`() {
            let address = Socket.Address.IPv4.loopback(port: 8080)
            #expect(address.storage.family == .inet)
            #expect(address.storage.ipv4 == address)
            #expect(address.storage.ipv6 == nil)
        }

        @Test
        func `an IPv6 address comes back from its storage with its segments`() {
            let address = Socket.Address.IPv6(segments: (0x2001, 0xdb8, 0, 0, 0, 0, 0xab, 1), port: 443, scopeId: 3)
            #expect(address.storage.family == .inet6)
            #expect(address.storage.ipv6 == address)
            #expect(address.storage.ipv4 == nil)
            #expect(address.segments.0 == 0x2001)
            #expect(address.segments.6 == 0xab)
            #expect(Socket.Address.IPv6.loopback(port: 0).segments.7 == 1)
        }

        @Test
        func `the system's code of a completion becomes the code of Winsock`() {
            #expect(Error::Error.Code.win32(1225).winsock == .WSAECONNREFUSED)
            #expect(Error::Error.Code.win32(64).winsock == .WSAECONNRESET)
            #expect(Error::Error.Code.win32(5).winsock == .win32(5))
        }

        @Test
        func `a datagram arrives whole, or cut to the room, and says which`() throws {
            let one = try Self.bound(.datagram)
            let other = try Self.bound(.datagram)
            let kind = try Socket.kind(one)
            #expect(kind == .datagram)
            let address = try Socket.localAddress(other)
            for (count, room, cut) in [(3, 4, false), (9, 4, true)] {
                let sent = try Socket.send(one, from: Self.bytes(1...UInt8(count)).span, to: address)
                #expect(sent == Cardinal(UInt(count)))
                var isTruncated = false
                var peer: Socket.Address.Storage?
                let received = try [Byte](capacity: room) { output in
                    let datagram = try Socket.datagram(other, into: &output)
                    isTruncated = datagram.isTruncated
                    peer = datagram.address
                }
                #expect(received == Self.bytes(1...UInt8(min(count, room))))
                #expect(isTruncated == cut)
                #expect(try peer?.ipv4 == Socket.localAddress(one).ipv4)
            }
        }

        @Test
        func `a poll tells the timeout, the socket and the other socket apart`() throws {
            let one = try Self.bound(.datagram)
            let other = try Self.bound(.datagram)
            let quiet = try Socket.Poll.wait(for: .readable, on: one, orReadable: other, timeout: .zero)
            #expect(quiet.socket.isEmpty && quiet.other.isEmpty)
            let writable = try Socket.Poll.wait(for: .writable, on: one, orReadable: other, timeout: nil)
            #expect(writable.socket.contains(.writable))
            _ = try Socket.send(one, from: Self.bytes(1...1).span, to: Socket.localAddress(other))
            let woken = try Socket.Poll.wait(for: .readable, on: one, orReadable: other, timeout: nil)
            #expect(woken.socket.isEmpty && woken.other.contains(.readable))
        }

        @Test
        func `an accept that does not block says so, and one that finds a connection names its peer`() throws {
            let listener = try Self.bound(.stream)
            try Socket.listen(listener, backlog: .small)
            try Socket.setBlocking(listener, .disabled)
            do throws(Socket.Error) {
                _ = try Socket.Accept.accept(listener)
                Issue.record("accepted")
            } catch {
                #expect(error.code == .WSAEWOULDBLOCK)
            }
            let client = try Self.bound(.stream)
            let started = try Socket.Connect.start(client, address: Socket.localAddress(listener))
            #expect(started == .connected)
            try Socket.setBlocking(listener, .enabled)
            let accepted = try Socket.Accept.accept(listener)
            #expect(try accepted.address.ipv4 == Socket.localAddress(client).ipv4)
            let sent = try Socket.send(client, from: Self.bytes(1...3).span)
            #expect(sent == 3)
            try Socket.setBlocking(accepted.descriptor, .enabled)
            let received = try [Byte](capacity: 8) { output in
                _ = try Socket.receive(accepted.descriptor, into: &output)
            }
            #expect(received == Self.bytes(1...3))
        }
    }
#endif
