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
    @_spi(Syscall) import Error

    extension Microsoft.Windows.`32`.Kernel.Socket {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `startup succeeds`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            #expect(Microsoft.Windows.`32`.Kernel.Socket.cleanup())
        }

        @Test
        func `startup and cleanup can be called multiple times`() throws {

            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            #expect(Microsoft.Windows.`32`.Kernel.Socket.cleanup())
            #expect(Microsoft.Windows.`32`.Kernel.Socket.cleanup())
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `create TCP socket`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(
                family: .inet,
                type: .stream,
                protocol: .tcp
            )

            let sockIsValid = sock.isValid
            #expect(sockIsValid)
        }

        @Test
        func `create UDP socket`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(
                family: .inet,
                type: .datagram,
                protocol: .udp
            )

            let sockIsValid = sock.isValid
            #expect(sockIsValid)
        }

        @Test
        func `create IPv6 socket`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(
                family: .inet6,
                type: .stream,
                protocol: .tcp
            )

            let sockIsValid = sock.isValid
            #expect(sockIsValid)
        }

        @Test
        func `close socket succeeds`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)
            Microsoft.Windows.`32`.Kernel.Socket.close(sock)

        }

        @Test
        func `create multiple sockets are independent`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock1 = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)

            let sock2 = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)

            #expect(sock1._rawValue != sock2._rawValue)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `Family.inet exists`() {
            let family = Microsoft.Windows.`32`.Kernel.Socket.Family.inet
            #expect(family.rawValue == AF_INET)
        }

        @Test
        func `Family.inet6 exists`() {
            let family = Microsoft.Windows.`32`.Kernel.Socket.Family.inet6
            #expect(family.rawValue == AF_INET6)
        }

        @Test
        func `Family.unspec exists`() {
            let family = Microsoft.Windows.`32`.Kernel.Socket.Family.unspec
            #expect(family.rawValue == AF_UNSPEC)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `Kind.stream exists`() {
            let type = Microsoft.Windows.`32`.Kernel.Socket.Kind.stream
            #expect(type.rawValue == SOCK_STREAM)
        }

        @Test
        func `Kind.datagram exists`() {
            let type = Microsoft.Windows.`32`.Kernel.Socket.Kind.datagram
            #expect(type.rawValue == SOCK_DGRAM)
        }

        @Test
        func `Kind.raw exists`() {
            let type = Microsoft.Windows.`32`.Kernel.Socket.Kind.raw
            #expect(type.rawValue == SOCK_RAW)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        fileprivate typealias Proto = `Protocol`
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `Protocol.tcp exists`() {
            let proto = Microsoft.Windows.`32`.Kernel.Socket.Proto.tcp
            #expect(proto.rawValue == IPPROTO_TCP.rawValue)
        }

        @Test
        func `Protocol.udp exists`() {
            let proto = Microsoft.Windows.`32`.Kernel.Socket.Proto.udp
            #expect(proto.rawValue == IPPROTO_UDP.rawValue)
        }

        @Test
        func `Protocol.default exists`() {
            let proto = Microsoft.Windows.`32`.Kernel.Socket.Proto.default
            #expect(proto.rawValue == 0)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `htons converts port correctly`() {
            let port: UInt16 = 8080
            let networkOrder = Microsoft.Windows.`32`.Kernel.Socket.htons(port)
            let hostOrder = Microsoft.Windows.`32`.Kernel.Socket.ntohs(networkOrder)
            #expect(hostOrder == port)
        }

        @Test
        func `htonl converts value correctly`() {
            let value: UInt32 = 0x1234_5678
            let networkOrder = Microsoft.Windows.`32`.Kernel.Socket.htonl(value)
            let hostOrder = Microsoft.Windows.`32`.Kernel.Socket.ntohl(networkOrder)
            #expect(hostOrder == value)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `setReuseAddress succeeds`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)

            try Microsoft.Windows.`32`.Kernel.Socket.setReuseAddress(sock, .enabled)
        }

        @Test
        func `setNoDelay succeeds on TCP socket`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(
                family: .inet,
                type: .stream,
                protocol: .tcp
            )

            try Microsoft.Windows.`32`.Kernel.Socket.setNoDelay(sock, .enabled)
        }

        @Test
        func `setKeepAlive succeeds`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)

            try Microsoft.Windows.`32`.Kernel.Socket.setKeepAlive(sock, .enabled)
        }

        @Test
        func `setReceiveBuffer succeeds`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)

            try Microsoft.Windows.`32`.Kernel.Socket.setReceiveBuffer(sock, size: 65536)
        }

        @Test
        func `setSendBuffer succeeds`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)

            try Microsoft.Windows.`32`.Kernel.Socket.setSendBuffer(sock, size: 65536)
        }

        @Test
        func `getError returns zero for new socket`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)

            let error = try Microsoft.Windows.`32`.Kernel.Socket.getError(sock)
            #expect(error == 0)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `OptionLevel.socket exists`() {
            let level = Microsoft.Windows.`32`.Kernel.Socket.OptionLevel.socket
            #expect(level.rawValue == SOL_SOCKET)
        }

        @Test
        func `OptionLevel.tcp exists`() {
            let level = Microsoft.Windows.`32`.Kernel.Socket.OptionLevel.tcp
            #expect(level.rawValue == IPPROTO_TCP.rawValue)
        }

        @Test
        func `OptionLevel.ipv4 exists`() {
            let level = Microsoft.Windows.`32`.Kernel.Socket.OptionLevel.ipv4
            #expect(level.rawValue == IPPROTO_IP)
        }

        @Test
        func `OptionLevel.ipv6 exists`() {
            let level = Microsoft.Windows.`32`.Kernel.Socket.OptionLevel.ipv6
            #expect(level.rawValue == IPPROTO_IPV6.rawValue)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `OptionName.reuseAddr exists`() {
            let name = Microsoft.Windows.`32`.Kernel.Socket.OptionName.reuseAddr
            #expect(name.rawValue == SO_REUSEADDR)
        }

        @Test
        func `OptionName.keepAlive exists`() {
            let name = Microsoft.Windows.`32`.Kernel.Socket.OptionName.keepAlive
            #expect(name.rawValue == SO_KEEPALIVE)
        }

        @Test
        func `OptionName.tcpNoDelay exists`() {
            let name = Microsoft.Windows.`32`.Kernel.Socket.OptionName.tcpNoDelay
            #expect(name.rawValue == TCP_NODELAY)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `Backlog.default exists`() {
            let backlog = Kernel.Socket.Backlog.default
            #expect(backlog.rawValue == 128)
        }

        @Test
        func `Backlog.small exists`() {
            let backlog = Kernel.Socket.Backlog.small
            #expect(backlog.rawValue == 16)
        }

        @Test
        func `Backlog.large exists`() {
            let backlog = Kernel.Socket.Backlog.large
            #expect(backlog.rawValue == 4096)
        }

        @Test
        func `Backlog.max exists`() {
            let backlog = Kernel.Socket.Backlog.max
            #expect(backlog.rawValue == SOMAXCONN)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `Shutdown.How.sdReceive exists`() {
            let how = Kernel.Socket.Shutdown.How.sdReceive
            #expect(how == SD_RECEIVE)
        }

        @Test
        func `Shutdown.How.sdSend exists`() {
            let how = Kernel.Socket.Shutdown.How.sdSend
            #expect(how == SD_SEND)
        }

        @Test
        func `Shutdown.How.sdBoth exists`() {
            let how = Kernel.Socket.Shutdown.How.sdBoth
            #expect(how == SD_BOTH)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.Unit {
        @Test
        func `SendOptions.none exists`() {
            let flags = Microsoft.Windows.`32`.Kernel.Socket.SendOptions.none
            #expect(flags.rawValue == 0)
        }

        @Test
        func `SendOptions.outOfBand exists`() {
            let flags = Microsoft.Windows.`32`.Kernel.Socket.SendOptions.outOfBand
            #expect(flags.rawValue == MSG_OOB)
        }

        @Test
        func `ReceiveOptions.none exists`() {
            let flags = Microsoft.Windows.`32`.Kernel.Socket.ReceiveOptions.none
            #expect(flags.rawValue == 0)
        }

        @Test
        func `ReceiveOptions.peek exists`() {
            let flags = Microsoft.Windows.`32`.Kernel.Socket.ReceiveOptions.peek
            #expect(flags.rawValue == MSG_PEEK)
        }

        @Test
        func `ReceiveOptions.waitAll exists`() {
            let flags = Microsoft.Windows.`32`.Kernel.Socket.ReceiveOptions.waitAll
            #expect(flags.rawValue == MSG_WAITALL)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Test.EdgeCase {
        @Test
        func `create and immediately close many sockets`() throws {
            try Microsoft.Windows.`32`.Kernel.Socket.startup()
            defer { Microsoft.Windows.`32`.Kernel.Socket.cleanup() }

            for _ in 0..<100 {
                let sock = try Microsoft.Windows.`32`.Kernel.Socket.create(family: .inet, type: .stream)
                Microsoft.Windows.`32`.Kernel.Socket.close(sock)
            }
        }

        @Test
        func `invalid socket descriptor`() {
            let invalid = Kernel.Socket.Descriptor.invalid
            let invalidIsValid = invalid.isValid
            #expect(!invalidIsValid)
            #expect(invalid._rawValue == UInt.max)
        }
    }

#endif
