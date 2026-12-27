#if Kernel && os(Windows)

    import Path
    import Testing
    import Microsoft_Windows_32_Kernel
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

    enum `Path+Windows Tests` {}

    extension `Path+Windows Tests` {
        @Suite
        struct `Path + Win32 grammar` {
            @Test func absolute() {
                let a: Path = #"C:\Users\a"#
                let b: Path = "C:/Users/a"
                let unc: Path = #"\\server\share\x"#
                let rel: Path = #"Users\a"#
                let driveRel: Path = "C:x"
                #expect(a.isAbsolute && b.isAbsolute && unc.isAbsolute)
                #expect(rel.isRelative && driveRel.isRelative)
            }
            @Test func `interpolated literals`() {
                let name = "a"
                let path: Path = #"C:\Users\\#(name)"#
                #expect(path == #"C:\Users\a"#)
            }
            @Test func roots() {
                let c: Path = #"C:\"#
                let unc: Path = #"\\server\share"#
                let deep: Path = #"\\server\share\x"#
                #expect(c.isRoot && unc.isRoot && !deep.isRoot)
            }
            @Test func parents() {
                let p: Path = #"C:\Users\a"#
                #expect(p.parent == #"C:\Users"#)
                #expect(p.parent?.parent == #"C:\"#)
                #expect(p.parent?.parent?.parent == nil)
                let mixed: Path = "C:/Users/a"
                #expect(mixed.parent == "C:/Users")
                let rooted: Path = #"\a"#
                #expect(rooted.parent == #"\"#)
                #expect(rooted.parent?.parent == nil)
            }
            @Test func components() {
                let p: Path = #"C:\Users\\a/b\"#
                #expect(p.components.map(\.string) == ["C:", "Users", "a", "b"])
                #expect(p.lastComponent?.string == "b")
            }
            @Test func appending() {
                let p: Path = #"C:\Users"#
                #expect(p / "a" == #"C:\Users\a"#)
                let slash: Path = #"C:\Users\"#
                #expect(slash / "a" == #"C:\Users\a"#)
                let abs: Path = #"D:\x"#
                #expect(p / abs == #"D:\x"#)
            }
            @Test func relative() {
                let p: Path = #"C:\Users\a\b.txt"#
                let base: Path = "C:/Users"
                #expect(p.relative(to: base) == #"a\b.txt"#)
                #expect(p.relative(to: p) == ".")
            }
            @Test func filenames() {
                for (text, error) in [
                    ("CON", Microsoft.Windows32.Component.Error.reservedName), ("nul.txt", .reservedName),
                    ("a:b", .containsReservedCharacter), ("a.", .trailingDotOrSpace), ("a\\b", .containsPathSeparator),
                    ("", .empty),
                ] {
                    #expect(throws: error) { _ = try Microsoft.Windows32.Component(text) }
                }
                #expect(throws: Never.self) { _ = try Microsoft.Windows32.Component("..") }
                #expect(throws: Never.self) { _ = try Microsoft.Windows32.Component("console.txt") }
            }

            @Test func `an unchecked name takes text that is no name`() {
                #expect(Microsoft.Windows32.Component(unchecked: "").string.isEmpty)
                #expect(Microsoft.Windows32.Component(unchecked: "a\u{7F}b").string == "a\u{7F}b")
                #expect(throws: Microsoft.Windows32.Component.Error.containsControlCharacters) {
                    _ = try Microsoft.Windows32.Component("a\u{7F}b")
                }
            }

            @Test func `text gets backslashes, except in a verbatim path`() throws {
                #expect(Path("C:/Users/a").string == #"C:\Users\a"#)
                #expect(Path(#"\\?\C:/x"#).string == #"\\?\C:/x"#)
                #expect(Path("//server/share").string == #"\\server\share"#)
            }
        }
    }

#endif
