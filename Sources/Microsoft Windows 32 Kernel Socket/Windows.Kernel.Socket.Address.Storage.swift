#if StandardLibraryExtensions && os(Windows)
    public import IETF_RFC_768
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.Socket.Address {

        @frozen public struct Storage: Sendable {
            internal var value: sockaddr_storage
            internal var length: Int32

            public init() {
                self.value = sockaddr_storage()
                self.length = Int32(MemoryLayout<sockaddr_storage>.size)
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.Socket.Address.Storage {

        @unsafe
        internal init(copying address: UnsafePointer<sockaddr>?, length: Int32) {
            self.init()
            guard let address = unsafe address, length > 0 else {
                self.length = 0
                return
            }
            let count = min(Int(length), MemoryLayout<sockaddr_storage>.size)
            Swift.withUnsafeMutableBytes(of: &value) { storage in
                unsafe storage.copyMemory(from: UnsafeRawBufferPointer(start: address, count: count))
            }
            self.length = Int32(count)
        }

        public var family: Microsoft.Windows.`32`.Kernel.Socket.Family {
            Microsoft.Windows.`32`.Kernel.Socket.Family(rawValue: Int32(value.ss_family))
        }

        internal func withUnsafeAddress<Result, Failure: Swift.Error>(
            _ body: (UnsafePointer<sockaddr>, Int32) throws(Failure) -> Result
        ) throws(Failure) -> Result {
            try Swift.withUnsafePointer(to: value) { pointer throws(Failure) in
                try unsafe pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { address throws(Failure) in
                    try unsafe body(address, length)
                }
            }
        }

        internal mutating func withUnsafeMutableAddress<Result, Failure: Swift.Error>(
            _ body: (UnsafeMutablePointer<sockaddr>, UnsafeMutablePointer<Int32>) throws(Failure) ->
                Result
        ) throws(Failure) -> Result {
            try Swift.withUnsafeMutablePointer(to: &value) { pointer throws(Failure) in
                try unsafe pointer.withMemoryRebound(to: sockaddr.self, capacity: 1) { address throws(Failure) in
                    try unsafe body(address, &length)
                }
            }
        }
    }
    extension Microsoft.Windows.`32`.Kernel.Socket.Address.Storage {

        public static func loopback(port: IETF.RFC.`768`.Port = 0) -> Self {
            var address = Self()
            unsafe address.withUnsafeMutableAddress { pointer, length in
                unsafe pointer.withMemoryRebound(to: sockaddr_in.self, capacity: 1) { inet in
                    unsafe inet.pointee.sin_family = ADDRESS_FAMILY(AF_INET)
                    unsafe inet.pointee.sin_port = port.bigEndian
                    unsafe inet.pointee.sin_addr.S_un.S_addr = UInt32(0x7F00_0001).bigEndian
                }
                unsafe length.pointee = Int32(MemoryLayout<sockaddr_in>.size)
            }
            return address
        }
    }
#endif
