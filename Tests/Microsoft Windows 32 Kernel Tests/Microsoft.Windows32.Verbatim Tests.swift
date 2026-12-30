#if Kernel
    import Testing

    import Microsoft_Windows_32

    #if File && Directory && os(Windows)
        import WinSDK
        import Error
        import Path

        import Microsoft_Windows_32_Kernel
        import Microsoft_Windows_32_Kernel_Directory
        import Microsoft_Windows_32_Kernel_File
    #endif

    @Suite struct `Microsoft.Windows32.Verbatim Tests` {

        private static let long = Swift.String(repeating: "a", count: 300)

        private static func form(_ full: Swift.String) -> Swift.String? {
            Microsoft.Windows32.Verbatim(full: Array(full.utf16)).map {
                Swift.String(decoding: $0.units, as: UTF16.self)
            }
        }

        @Test(arguments: [#"C:\a"#, "relative", #"\\server\share"#])
        func `a short full path is used as written`(path: Swift.String) {
            #expect(Self.form(path) == nil)
        }

        @Test
        func `a long drive path takes the prefix`() {
            #expect(Self.form(#"C:\"# + Self.long) == #"\\?\C:\"# + Self.long)
        }

        @Test
        func `a long UNC path takes the UNC prefix`() {
            #expect(Self.form(#"\\server\share\"# + Self.long) == #"\\?\UNC\server\share\"# + Self.long)
        }

        @Test(arguments: [#"\\?\C:\"#, #"\\.\pipe\"#, #"\??\C:\"#, "//./pipe/"])
        func `a device or extended name is taken as written`(prefix: Swift.String) {
            #expect(Self.form(prefix + Self.long) == nil)
            #expect(!Microsoft.Windows32.Verbatim.resolves(Array((prefix + Self.long).utf16)))
        }

        @Test
        func `only a relative or long path is resolved`() {
            #expect(!Microsoft.Windows32.Verbatim.resolves(Array(#"C:\a"#.utf16)))
            #expect(Microsoft.Windows32.Verbatim.resolves(Array("a".utf16)))
            #expect(Microsoft.Windows32.Verbatim.resolves(Array((#"C:\"# + Self.long).utf16)))
        }
    }

    #if File && Directory && os(Windows)
        extension `Microsoft.Windows32.Verbatim Tests` {

            private static func withDeepDirectory(unique name: Swift.String, _ body: (Swift.String) throws -> Void) throws {
                var buffer = [WCHAR](repeating: 0, count: 261)
                let length = unsafe GetTempPathW(261, &buffer)
                try #require(length > 0 && length <= 260)
                var path = Swift.String(decoding: buffer.prefix(Int(length)), as: UTF16.self)
                var made: [Swift.String] = []
                defer {
                    for directory in made.reversed() {
                        if let directory = try? Path(validating: directory) {
                            try? Microsoft.Windows32.Kernel.Directory.Remove.remove(path: directory)
                        }
                    }
                }
                path += "long_\(name)_\(GetCurrentProcessId())_\(GetTickCount64())"
                while true {
                    try Microsoft.Windows32.Kernel.Directory.Create.create(path: Path(validating: path))
                    made.append(path)
                    if path.utf16.count > 300 { break }
                    path += "\\" + Swift.String(repeating: "d", count: 60)
                }
                try body(path)
            }

            @Test
            func `a file below a long directory is created, written, read, renamed and deleted`() throws {
                try Self.withDeepDirectory(unique: "file") { directory in
                    let first = try Path(validating: directory + "\\first")
                    let second = try Path(validating: directory + "\\second")
                    defer {
                        try? Microsoft.Windows32.Kernel.File.Delete.delete(path: first)
                        try? Microsoft.Windows32.Kernel.File.Delete.delete(path: second)
                    }
                    let value: [UInt8] = [1, 2, 3]
                    do {
                        let descriptor = try Microsoft.Windows32.Kernel.File.Open.open(
                            path: first,
                            mode: .write,
                            options: [.create, .exclusive]
                        )
                        let written = try Microsoft.Windows32.Kernel.IO.Write.write(descriptor, from: value.span.bytes)
                        #expect(written == 3)
                    }
                    do {
                        let descriptor = try Microsoft.Windows32.Kernel.File.Open.open(path: first, mode: .read, options: [])
                        var read: [UInt8] = [0, 0, 0]
                        var span = read.mutableSpan
                        var bytes = span.mutableBytes
                        let count = try Microsoft.Windows32.Kernel.IO.Read.read(descriptor, into: &bytes)
                        #expect(count == 3)
                        #expect(read == value)
                    }
                    let stats = try Microsoft.Windows32.Kernel.File.Stats.get(path: first.view)
                    #expect(stats.size == 3)
                    try Microsoft.Windows32.Kernel.File.Move.move(from: first.view, to: second.view)
                    let left = Microsoft.Windows32.Kernel.File.exists(path: first)
                    let arrived = Microsoft.Windows32.Kernel.File.exists(path: second)
                    #expect(!left)
                    #expect(arrived)
                    try Microsoft.Windows32.Kernel.File.Delete.delete(path: second)
                    let remains = Microsoft.Windows32.Kernel.File.exists(path: second)
                    #expect(!remains)
                }
            }

            @Test
            func `a name of 300 characters is an invalid name`() throws {
                try Self.withDeepDirectory(unique: "name") { directory in
                    let path = try Path(validating: directory + "\\" + Swift.String(repeating: "n", count: 300))
                    do throws(Microsoft.Windows32.Kernel.File.Open.Error) {
                        _ = try Microsoft.Windows32.Kernel.File.Open.open(path: path, mode: .write, options: [.create])
                        Issue.record("The file was created")
                    } catch {
                        #expect(error == .init(code: .win32(UInt32(ERROR_INVALID_NAME))))
                    }
                }
            }
        }
    #endif
#endif
