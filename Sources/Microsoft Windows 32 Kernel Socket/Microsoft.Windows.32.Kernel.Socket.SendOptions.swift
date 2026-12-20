#if StandardLibraryExtensions && os(Windows)
    internal import Error
    package import WinSDK

    extension UInt32 {

        package init(_ options: Microsoft.Windows.`32`.Kernel.Socket.SendOptions) {
            self.init(bitPattern: options.flags)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        @frozen public struct SendOptions: OptionSet, Sendable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }

            package var flags: Int32 {
                rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.SendOptions {

        public static let outOfBand = Self(rawValue: MSG_OOB)

        public static let dontRoute = Self(rawValue: MSG_DONTROUTE)

        public static let none: Self = []
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        package static func send(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            buffer: UnsafeRawPointer,
            length: Int,
            flags: SendOptions = .none
        ) throws(Error) -> Int {
            unsafe try send(socket._rawValue, buffer: buffer, length: length, flags: flags)
        }

        package static func send(
            _ socket: UInt,
            buffer: UnsafeRawPointer,
            length: Int,
            flags: SendOptions = .none
        ) throws(Error) -> Int {
            let result = unsafe WinSDK.send(
                SOCKET(socket),
                buffer.assumingMemoryBound(to: CChar.self),
                Int32(length),
                flags.flags
            )
            guard result != SOCKET_ERROR else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
            return Int(result)
        }

        package static func send(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            buffer: UnsafeBufferPointer<UInt8>,
            flags: SendOptions = .none
        ) throws(Error) -> Int {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            return unsafe try send(socket, buffer: baseAddress, length: buffer.count, flags: flags)
        }

        package static func sendTo(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            buffer: UnsafeRawPointer,
            length: Int,
            destAddr: UnsafePointer<sockaddr>,
            destAddrLength: Int32,
            flags: SendOptions = .none
        ) throws(Error) -> Int {
            unsafe try sendTo(
                socket._rawValue,
                buffer: buffer,
                length: length,
                destAddr: destAddr,
                destAddrLength: destAddrLength,
                flags: flags
            )
        }

        package static func sendTo(
            _ socket: UInt,
            buffer: UnsafeRawPointer,
            length: Int,
            destAddr: UnsafePointer<sockaddr>,
            destAddrLength: Int32,
            flags: SendOptions = .none
        ) throws(Error) -> Int {
            let result = unsafe WinSDK.sendto(
                SOCKET(socket),
                buffer.assumingMemoryBound(to: CChar.self),
                Int32(length),
                flags.flags,
                destAddr,
                destAddrLength
            )
            guard result != SOCKET_ERROR else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
            return Int(result)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public static func send(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            from span: Swift.Span<UInt8>,
            to address: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage,
            flags: SendOptions = .none
        ) throws(Error) -> Cardinal {
            let sent = try span.withUnsafeBytes { buffer throws(Error) in
                var zero: UInt8 = 0
                return try Swift.withUnsafePointer(to: &zero) { fallback throws(Error) in
                    unsafe try address.withUnsafeAddress { pointer, length throws(Error) in
                        unsafe try sendTo(
                            socket._rawValue,
                            buffer: buffer.baseAddress ?? UnsafeRawPointer(fallback),
                            length: buffer.count,
                            destAddr: pointer,
                            destAddrLength: length,
                            flags: flags
                        )
                    }
                }
            }
            return Cardinal(UInt(sent))
        }
    }

#endif
