#if Kernel
    import Path
    #if os(Windows)
        public import String
    #endif

    extension Microsoft.Windows32.Kernel.Directory {

        // UNFROZEN: more facts from the find data, such as size or times, may join.
        public struct Entry: Sendable {

            public let rawName: [UInt16]

            public let inode: Microsoft.Windows32.Kernel.Inode?

            public let type: Microsoft.Windows32.Kernel.File.Stats.Kind?

            public init(
                rawName: [UInt16],
                inode: Microsoft.Windows32.Kernel.Inode? = nil,
                type: Microsoft.Windows32.Kernel.File.Stats.Kind? = nil
            ) {
                precondition(rawName.last == 0)
                self.rawName = rawName
                self.inode = inode
                self.type = type
            }

        }
    }

    extension Microsoft.Windows32.Kernel.Directory.Entry {

        public var isDotOrDotDot: Bool {
            rawName == [0x002E, 0x0000] || rawName == [0x002E, 0x002E, 0x0000]
        }

        #if os(Windows)

            public func withName<R, E: Swift.Error>(
                _ body: (borrowing Path.Borrowed) throws(E) -> R
            ) throws(E) -> R {
                let result: Swift.Result<R, E> = rawName.withUnsafeBufferPointer { buffer in
                    let view = unsafe Path.Borrowed(buffer.nonEmptyBaseAddress, count: Cardinal(UInt(buffer.dropLast().count)))
                    do throws(E) {
                        return .success(try body(view))
                    } catch {
                        return .failure(error)
                    }
                }
                return try result.get()
            }

            public var name: Path.Borrowed {
                @_lifetime(borrow self)
                borrowing get {
                    let ptr = rawName.withUnsafeBufferPointer { unsafe $0.nonEmptyBaseAddress }
                    let view = unsafe Path.Borrowed(ptr, count: Cardinal(UInt(rawName.dropLast().count)))
                    return unsafe _overrideLifetime(view, borrowing: self)
                }
            }
        #endif
    }

    extension Microsoft.Windows32.Kernel.Directory.Entry: Swift.Equatable {}
    extension Microsoft.Windows32.Kernel.Directory.Entry: Swift.Hashable {}
#endif
