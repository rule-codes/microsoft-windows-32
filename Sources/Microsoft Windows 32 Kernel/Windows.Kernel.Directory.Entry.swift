#if Kernel
    import Path
    #if os(Windows)
        public import String
    #endif

    extension Microsoft.Windows.`32`.Kernel.Directory {

        // UNFROZEN: more facts from the find data, such as size or times, may join.
        public struct Entry: Sendable {

            public let rawName: [UInt16]

            public let inode: Microsoft.Windows.`32`.Kernel.Inode?

            public let type: Microsoft.Windows.`32`.Kernel.File.Stats.Kind?

            public init(
                rawName: [UInt16],
                inode: Microsoft.Windows.`32`.Kernel.Inode? = nil,
                type: Microsoft.Windows.`32`.Kernel.File.Stats.Kind? = nil
            ) {
                precondition(
                    rawName.last == 0,
                    "Directory.Entry rawName must be a non-empty, null-terminated sequence"
                )
                self.rawName = rawName
                self.inode = inode
                self.type = type
            }

        }
    }

    extension Microsoft.Windows.`32`.Kernel.Directory.Entry {

        public var isDotOrDotDot: Bool {
            rawName == [0x002E, 0x0000] || rawName == [0x002E, 0x002E, 0x0000]
        }

        #if os(Windows)

            public func withName<R, E: Swift.Error>(
                _ body: (borrowing Path.Borrowed) throws(E) -> R
            ) throws(E) -> R {
                let result: Swift.Result<R, E> = rawName.withUnsafeBufferPointer { buffer in
                    // swift-linter:disable:next count minus one
                    // REASON: the buffer holds the C name with its NUL terminator, as WIN32_FIND_DATAW gives it; the view is the name without the terminator.
                    let view = unsafe Path.Borrowed(buffer.nonEmptyBaseAddress, count: Cardinal(UInt(buffer.count - 1)))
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
                    // swift-linter:disable:next count minus one
                    // REASON: the buffer holds the C name with its NUL terminator, as WIN32_FIND_DATAW gives it; the view is the name without the terminator.
                    let view = unsafe Path.Borrowed(ptr, count: Cardinal(UInt(rawName.count - 1)))
                    return unsafe _overrideLifetime(view, borrowing: self)
                }
            }
        #endif
    }
#endif
