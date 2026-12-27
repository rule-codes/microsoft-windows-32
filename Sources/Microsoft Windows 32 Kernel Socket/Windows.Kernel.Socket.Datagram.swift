#if StandardLibraryExtensions && os(Windows)
    public import Byte
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Socket {

        public struct Datagram: Sendable {

            public let address: Address.Storage

            public let isTruncated: Bool
        }
    }

    extension Microsoft.Windows32.Kernel.Socket {

        public static func receive(
            _ socket: borrowing Descriptor,
            into output: inout OutputSpan<Byte>
        ) throws(Error) -> Cardinal {
            let raw = socket._rawValue
            return try unsafe output.withUnsafeMutableBufferPointer { buffer, count throws(Error) in
                let free = unsafe UnsafeMutableRawBufferPointer(UnsafeMutableBufferPointer(rebasing: buffer[count...]))
                guard let base = free.baseAddress else { return .zero }
                let received = try unsafe receive(raw, buffer: base, length: free.count)
                count += received
                return Cardinal(UInt(received))
            }
        }

        public static func send(
            _ socket: borrowing Descriptor,
            from bytes: Span<Byte>
        ) throws(Error) -> Cardinal {
            let raw = socket._rawValue
            return try bytes.withUnsafeBytes { buffer throws(Error) in
                var zero: UInt8 = 0
                let sent = try Swift.withUnsafePointer(to: &zero) { fallback throws(Error) in
                    try unsafe send(
                        raw,
                        buffer: buffer.baseAddress ?? UnsafeRawPointer(fallback),
                        length: buffer.count
                    )
                }
                return Cardinal(UInt(sent))
            }
        }

        public static func send(
            _ socket: borrowing Descriptor,
            from bytes: Span<Byte>,
            to address: Address.Storage
        ) throws(Error) -> Cardinal {
            let raw = socket._rawValue
            return try bytes.withUnsafeBytes { buffer throws(Error) in
                var zero: UInt8 = 0
                let sent = try Swift.withUnsafePointer(to: &zero) { fallback throws(Error) in
                    try unsafe address.withUnsafeAddress { pointer, length throws(Error) in
                        try unsafe sendTo(
                            raw,
                            buffer: buffer.baseAddress ?? UnsafeRawPointer(fallback),
                            length: buffer.count,
                            destAddr: pointer,
                            destAddrLength: length
                        )
                    }
                }
                return Cardinal(UInt(sent))
            }
        }

        // SOURCE: Microsoft Win32 API, winsock2.h, recvfrom: a datagram longer than the buffer fills it and fails with WSAEMSGSIZE.
        public static func datagram(
            _ socket: borrowing Descriptor,
            into output: inout OutputSpan<Byte>
        ) throws(Error) -> Datagram {
            let raw = socket._rawValue
            return try unsafe output.withUnsafeMutableBufferPointer { buffer, count throws(Error) in
                let free = unsafe UnsafeMutableRawBufferPointer(UnsafeMutableBufferPointer(rebasing: buffer[count...]))
                let room = min(free.count, Int(Int32.max))
                var address = Address.Storage()
                var zero: UInt8 = 0
                do throws(Error) {
                    count += try Swift.withUnsafeMutablePointer(to: &zero) { fallback throws(Error) in
                        try unsafe address.withUnsafeMutableAddress { pointer, length throws(Error) in
                            try unsafe receiveFrom(
                                raw,
                                buffer: free.baseAddress ?? UnsafeMutableRawPointer(fallback),
                                length: room,
                                srcAddr: pointer,
                                srcAddrLength: length
                            )
                        }
                    }
                    return Datagram(address: address, isTruncated: false)
                } catch  where error.code == .WSAEMSGSIZE {
                    count += room
                    return Datagram(address: address, isTruncated: true)
                }
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Socket {

        // SOURCE: Microsoft Win32 API, winsock2.h, FIONBIO
        public static func setBlocking(
            _ socket: borrowing Descriptor,
            _ setting: Setting
        ) throws(Error) {
            var value: UInt32 = setting == .enabled ? 0 : 1
            let result = unsafe ioctlsocket(SOCKET(socket._rawValue), Int32(bitPattern: 0x8004_667E), &value)
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }

        public static func kind(_ socket: borrowing Descriptor) throws(Error) -> Kind {
            Kind(rawValue: try getIntOption(socket, level: .socket, name: .type))
        }
    }
#endif
