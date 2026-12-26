#if Directory && os(Windows)
    import Testing

    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Directory
    import Microsoft_Windows_32_Kernel_IO

    @Suite struct `Windows.Kernel.Directory.Changes Tests` {}

    extension `Windows.Kernel.Directory.Changes Tests` {

        static func record(_ action: UInt32, _ name: Swift.String, last: Bool) -> [UInt8] {
            let units = Array(name.utf16)
            let size = (12 + units.count * 2 + 3) / 4 * 4
            var bytes: [UInt8] = []
            for value in [last ? 0 : UInt32(size), action, UInt32(units.count * 2)] {
                for shift in [0, 8, 16, 24] { bytes.append(UInt8(truncatingIfNeeded: value >> shift)) }
            }
            for unit in units { bytes += [UInt8(truncatingIfNeeded: unit), UInt8(truncatingIfNeeded: unit >> 8)] }
            while bytes.count < size { bytes.append(0) }
            return bytes
        }

        @Test
        func `a buffer of several records decodes, a long name too`() throws {
            let long = Swift.String(repeating: "long\\", count: 100) + "näme"
            let bytes = Self.record(1, "a.txt", last: false) + Self.record(3, long, last: true)

            let batch = try Microsoft.Windows32.Kernel.Directory.Changes.Batch(decoding: bytes)

            #expect(
                batch
                    == .records([
                        .init(action: .added, name: Array("a.txt".utf16)),
                        .init(action: .modified, name: Array(long.utf16)),
                    ])
            )
        }

        @Test
        func `a completion without bytes is an overflow`() throws {
            #expect(try Microsoft.Windows32.Kernel.Directory.Changes.Batch(decoding: []) == .overflow)
        }

        @Test
        func `bytes that are no record are refused`() {
            #expect(throws: Microsoft.Windows32.Kernel.Directory.Changes.Error.malformed) {
                try Microsoft.Windows32.Kernel.Directory.Changes.Batch(decoding: [0, 0, 0, 0, 1, 0, 0, 0])
            }
        }

        @Test
        func `a request that nothing answered is released`() throws {
            let path: Path = "."
            let request = try Microsoft.Windows32.Kernel.Directory.Changes.Request(path: path.view, filter: .security)
            try request.start()
        }

        @Test
        func `a request on a completion port that nothing answered is released, and the port reports its end`() throws {
            let path: Path = "."
            let port = try Microsoft.Windows32.Kernel.IO.Completion.Port.create()
            do {
                let request = try Microsoft.Windows32.Kernel.Directory.Changes.Request(path: path.view, filter: .security)
                try Microsoft.Windows32.Kernel.IO.Completion.Port.associate(port, handle: request.descriptor, key: 7)
                try request.start()
            }

            let item = try Microsoft.Windows32.Kernel.IO.Completion.Port.Dequeue.single(port, timeout: 10_000)

            #expect(item.key == 7)
            #expect(item.status != .ok)
        }
    }
#endif
