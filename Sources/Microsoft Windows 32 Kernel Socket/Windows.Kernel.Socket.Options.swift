#if StandardLibraryExtensions && os(Windows)
    internal import Error
    package import WinSDK

    extension Microsoft.Windows32.Kernel.Socket {

        @frozen public struct OptionLevel: RawRepresentable, Sendable, Equatable {
            public let rawValue: Int32

            public init(rawValue: Int32) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.OptionLevel {

        public static let socket = Self(rawValue: SOL_SOCKET)

        public static let tcp = Self(rawValue: IPPROTO_TCP.rawValue)

        public static let ipv4 = Self(rawValue: IPPROTO_IP)

        public static let ipv6 = Self(rawValue: IPPROTO_IPV6.rawValue)
    }

    extension Microsoft.Windows32.Kernel.Socket {

        package static func getOption(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            level: OptionLevel,
            name: OptionName,
            value: UnsafeMutableRawPointer,
            length: UnsafeMutablePointer<Int32>
        ) throws(Error) {
            unsafe try getOption(socket._rawValue, level: level, name: name, value: value, length: length)
        }

        package static func getOption(
            _ socket: UInt,
            level: OptionLevel,
            name: OptionName,
            value: UnsafeMutableRawPointer,
            length: UnsafeMutablePointer<Int32>
        ) throws(Error) {
            let result = unsafe WinSDK.getsockopt(
                SOCKET(socket),
                level.rawValue,
                name.rawValue,
                value.assumingMemoryBound(to: CChar.self),
                length
            )
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }

        package static func setOption(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            level: OptionLevel,
            name: OptionName,
            value: UnsafeRawPointer,
            length: Int32
        ) throws(Error) {
            unsafe try setOption(socket._rawValue, level: level, name: name, value: value, length: length)
        }

        package static func setOption(
            _ socket: UInt,
            level: OptionLevel,
            name: OptionName,
            value: UnsafeRawPointer,
            length: Int32
        ) throws(Error) {
            let result = unsafe WinSDK.setsockopt(
                SOCKET(socket),
                level.rawValue,
                name.rawValue,
                value.assumingMemoryBound(to: CChar.self),
                length
            )
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }

        public static func getBoolOption(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            level: OptionLevel,
            name: OptionName
        ) throws(Error) -> Bool {
            var value: Int32 = 0
            var length = Int32(MemoryLayout<Int32>.size)
            unsafe try getOption(socket, level: level, name: name, value: &value, length: &length)
            return value != 0
        }

        public static func setOption(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            level: OptionLevel,
            name: OptionName,
            setting: Setting
        ) throws(Error) {
            var intValue: Int32 = setting == .enabled ? 1 : 0
            unsafe try setOption(
                socket,
                level: level,
                name: name,
                value: &intValue,
                length: Int32(MemoryLayout<Int32>.size)
            )
        }

        public static func getIntOption(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            level: OptionLevel,
            name: OptionName
        ) throws(Error) -> Int32 {
            var value: Int32 = 0
            var length = Int32(MemoryLayout<Int32>.size)
            unsafe try getOption(socket, level: level, name: name, value: &value, length: &length)
            return value
        }

        public static func setIntOption(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            level: OptionLevel,
            name: OptionName,
            value: Int32
        ) throws(Error) {
            var intValue = value
            unsafe try setOption(
                socket,
                level: level,
                name: name,
                value: &intValue,
                length: Int32(MemoryLayout<Int32>.size)
            )
        }

        public static func setReuseAddress(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            _ setting: Setting
        ) throws(Error) {
            try setOption(socket, level: .socket, name: .reuseAddr, setting: setting)
        }

        public static func setNoDelay(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            _ setting: Setting
        ) throws(Error) {
            try setOption(socket, level: .tcp, name: .tcpNoDelay, setting: setting)
        }

        package static func getError(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor
        ) throws(Error) -> Int32 {
            try getIntOption(socket, level: .socket, name: .error)
        }

        public static func setReceiveBuffer(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            size: Int32
        ) throws(Error) {
            try setIntOption(socket, level: .socket, name: .receiveBuffer, value: size)
        }

        public static func setSendBuffer(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            size: Int32
        ) throws(Error) {
            try setIntOption(socket, level: .socket, name: .sendBuffer, value: size)
        }

        public static func setKeepAlive(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            _ setting: Setting
        ) throws(Error) {
            try setOption(socket, level: .socket, name: .keepAlive, setting: setting)
        }

        public static func setLinger(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            seconds: UInt16?
        ) throws(Error) {
            var value = linger()
            value.l_onoff = seconds == nil ? 0 : 1
            value.l_linger = seconds ?? 0
            unsafe try setOption(
                socket,
                level: .socket,
                name: .linger,
                value: &value,
                length: Int32(MemoryLayout<linger>.size)
            )
        }
    }

    extension Microsoft.Windows32.Kernel.Socket {

        package static func getSockName(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            address: UnsafeMutablePointer<sockaddr>,
            addressLength: UnsafeMutablePointer<Int32>
        ) throws(Error) {
            unsafe try getSockName(socket._rawValue, address: address, addressLength: addressLength)
        }

        package static func getSockName(
            _ socket: UInt,
            address: UnsafeMutablePointer<sockaddr>,
            addressLength: UnsafeMutablePointer<Int32>
        ) throws(Error) {
            let result = unsafe getsockname(SOCKET(socket), address, addressLength)
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }

        package static func getPeerName(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            address: UnsafeMutablePointer<sockaddr>,
            addressLength: UnsafeMutablePointer<Int32>
        ) throws(Error) {
            unsafe try getPeerName(socket._rawValue, address: address, addressLength: addressLength)
        }

        package static func getPeerName(
            _ socket: UInt,
            address: UnsafeMutablePointer<sockaddr>,
            addressLength: UnsafeMutablePointer<Int32>
        ) throws(Error) {
            let result = unsafe getpeername(SOCKET(socket), address, addressLength)
            guard result == 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
        }

        public static func localAddress(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor
        ) throws(Error) -> Microsoft.Windows32.Kernel.Socket.Address.Storage {
            var address = Microsoft.Windows32.Kernel.Socket.Address.Storage()
            unsafe try address.withUnsafeMutableAddress { pointer, length throws(Error) in
                unsafe try getSockName(socket._rawValue, address: pointer, addressLength: length)
            }
            return address
        }

        public static func peerAddress(
            _ socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor
        ) throws(Error) -> Microsoft.Windows32.Kernel.Socket.Address.Storage {
            var address = Microsoft.Windows32.Kernel.Socket.Address.Storage()
            unsafe try address.withUnsafeMutableAddress { pointer, length throws(Error) in
                unsafe try getPeerName(socket._rawValue, address: pointer, addressLength: length)
            }
            return address
        }
    }

#endif
