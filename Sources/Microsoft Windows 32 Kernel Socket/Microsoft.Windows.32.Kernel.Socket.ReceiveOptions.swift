#if StandardLibraryExtensions && os(Windows)
    internal import Error
    public import Standard_Library_Extensions_Span
    package import WinSDK

    extension UInt32 {

        package init(_ options: Microsoft.Windows.`32`.Kernel.Socket.ReceiveOptions) {
            self.init(bitPattern: options.flags)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        @frozen public struct ReceiveOptions: OptionSet, Sendable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }

            package var flags: Int32 {
                rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.ReceiveOptions {

        public static let peek = Self(rawValue: MSG_PEEK)

        public static let outOfBand = Self(rawValue: MSG_OOB)

        public static let waitAll = Self(rawValue: MSG_WAITALL)

        public static let none: Self = []
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        package static func receive(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            buffer: UnsafeMutableRawPointer,
            length: Int,
            flags: ReceiveOptions = .none
        ) throws(Error) -> Int {
            unsafe try receive(socket._rawValue, buffer: buffer, length: length, flags: flags)
        }

        package static func receive(
            _ socket: UInt,
            buffer: UnsafeMutableRawPointer,
            length: Int,
            flags: ReceiveOptions = .none
        ) throws(Error) -> Int {
            let result = unsafe WinSDK.recv(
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

        package static func receive(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            buffer: UnsafeMutableBufferPointer<UInt8>,
            flags: ReceiveOptions = .none
        ) throws(Error) -> Int {
            guard let baseAddress = buffer.baseAddress else {
                return 0
            }
            return unsafe try receive(socket, buffer: baseAddress, length: buffer.count, flags: flags)
        }

        package static func receiveFrom(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            buffer: UnsafeMutableRawPointer,
            length: Int,
            srcAddr: UnsafeMutablePointer<sockaddr>,
            srcAddrLength: UnsafeMutablePointer<Int32>,
            flags: ReceiveOptions = .none
        ) throws(Error) -> Int {
            unsafe try receiveFrom(
                socket._rawValue,
                buffer: buffer,
                length: length,
                srcAddr: srcAddr,
                srcAddrLength: srcAddrLength,
                flags: flags
            )
        }

        package static func receiveFrom(
            _ socket: UInt,
            buffer: UnsafeMutableRawPointer,
            length: Int,
            srcAddr: UnsafeMutablePointer<sockaddr>,
            srcAddrLength: UnsafeMutablePointer<Int32>,
            flags: ReceiveOptions = .none
        ) throws(Error) -> Int {
            let result = unsafe WinSDK.recvfrom(
                SOCKET(socket),
                buffer.assumingMemoryBound(to: CChar.self),
                Int32(length),
                flags.flags,
                srcAddr,
                srcAddrLength
            )
            guard result != SOCKET_ERROR else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
            return Int(result)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket {

        public static func receive(
            _ socket: borrowing Microsoft.Windows.`32`.Kernel.Socket.Descriptor,
            into span: inout Span<UInt8>.Mutable,
            flags: ReceiveOptions = .none
        ) throws(Error) -> (count: Cardinal, address: Microsoft.Windows.`32`.Kernel.Socket.Address.Storage) {
            try span.withUnsafeMutableBytes { buffer throws(Error) in
                var address = Microsoft.Windows.`32`.Kernel.Socket.Address.Storage()
                var zero: UInt8 = 0
                let count = try Swift.withUnsafeMutablePointer(to: &zero) {
                    fallback throws(Error) in
                    unsafe try address.withUnsafeMutableAddress { pointer, length throws(Error) in
                        unsafe try receiveFrom(
                            socket._rawValue,
                            buffer: buffer.baseAddress ?? UnsafeMutableRawPointer(fallback),
                            length: buffer.count,
                            srcAddr: pointer,
                            srcAddrLength: length,
                            flags: flags
                        )
                    }
                }
                return (count: Cardinal(UInt(count)), address: address)
            }
        }
    }

#endif
