#if Loader && os(Windows)
    import WinSDK
    import Testing

    @testable import Microsoft_Windows_32_Loader
    import Loader

    extension Microsoft.Windows32.Loader {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Loader.Test.Unit {
        @Test
        func `Loader namespace exists`() {
            _ = Microsoft.Windows32.Loader.self
        }

        @Test
        func `Loader.Library namespace exists`() {
            _ = Microsoft.Windows32.Loader.Library.self
        }

        @Test
        func `Loader.Symbol namespace exists`() {
            _ = Microsoft.Windows32.Loader.Symbol.self
        }
    }

    extension Microsoft.Windows32.Loader.Test.Unit {
        @Test
        func `open kernel32.dll succeeds`() throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            unsafe try Microsoft.Windows32.Loader.Library.close(handle)
        }

        @Test
        func `open user32.dll succeeds`() throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "user32.dll")
            unsafe try Microsoft.Windows32.Loader.Library.close(handle)
        }

        @Test
        func `open nonexistent library fails`() {

            do {
                _ = unsafe try Microsoft.Windows32.Loader.Library.open(path: "nonexistent_library_12345.dll")
                Issue.record("Expected Loader.Error")
            } catch {

            }
        }

        @Test
        func `getHandle for kernel32 succeeds`() throws {

            let handle = unsafe Microsoft.Windows32.Loader.Library.getHandle(moduleName: "kernel32.dll")
            unsafe #expect(handle != nil)
        }

        @Test
        func `getHandle for main executable succeeds`() {
            let handle = unsafe Microsoft.Windows32.Loader.Library.getHandle(moduleName: nil)
            unsafe #expect(handle != nil)
        }

        @Test
        func `getHandle for nonexistent module returns nil`() {
            let handle = unsafe Microsoft.Windows32.Loader.Library.getHandle(
                moduleName: "nonexistent_module_12345.dll"
            )
            unsafe #expect(handle == nil)
        }

        @Test
        func `open and close multiple times`() throws {
            for _ in 0..<10 {
                let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
                unsafe try Microsoft.Windows32.Loader.Library.close(handle)
            }
        }
    }

    extension Microsoft.Windows32.Loader.Test.Unit {
        @Test
        func `lookup GetLastError in kernel32 succeeds`() throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            defer { unsafe try? Microsoft.Windows32.Loader.Library.close(handle) }

            let symbol = unsafe try Microsoft.Windows32.Loader.Symbol.lookup(name: "GetLastError", in: .handle(handle))
            _ = unsafe symbol
        }

        @Test
        func `lookup GetCurrentProcessId in kernel32 succeeds`() throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            defer { unsafe try? Microsoft.Windows32.Loader.Library.close(handle) }

            let symbol = unsafe try Microsoft.Windows32.Loader.Symbol.lookup(
                name: "GetCurrentProcessId",
                in: .handle(handle)
            )
            _ = unsafe symbol
        }

        @Test
        func `lookup nonexistent symbol fails`() throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            defer { unsafe try? Microsoft.Windows32.Loader.Library.close(handle) }

            do {
                _ = unsafe try Microsoft.Windows32.Loader.Symbol.lookup(
                    name: "NonexistentFunction12345",
                    in: .handle(handle)
                )
                Issue.record("Expected Loader.Error")
            } catch {

            }
        }

        @Test(arguments: [UInt16.min, .max])
        func `lookup of an ordinal that no export has fails`(ordinal: UInt16) throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            defer { unsafe try? Microsoft.Windows32.Loader.Library.close(handle) }

            do {
                _ = unsafe try Microsoft.Windows32.Loader.Symbol.lookup(ordinal: ordinal, in: handle)
                Issue.record("Expected Loader.Error")
            } catch {

            }
        }

        @Test
        func `lookup with default scope`() throws {

            do {
                _ = unsafe try Microsoft.Windows32.Loader.Symbol.lookup(name: "GetLastError", in: .default)
            } catch {

            }
        }

        @Test
        func `lookup with next scope throws on Windows`() throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            defer { unsafe try? Microsoft.Windows32.Loader.Library.close(handle) }

            do {
                _ = unsafe try Microsoft.Windows32.Loader.Symbol.lookup(name: "GetLastError", in: .next)
                Issue.record("Expected Loader.Error")
            } catch {

            }
        }
    }

    extension Microsoft.Windows32.Loader.Test.Unit {
        @Test
        func `Options.dontResolveDllReferences exists`() {
            let flags = Microsoft.Windows32.Loader.Library.Options.dontResolveDllReferences
            #expect(flags.rawValue == DWORD(DONT_RESOLVE_DLL_REFERENCES))
        }

        @Test
        func `Options.loadLibraryAsDatafile exists`() {
            let flags = Microsoft.Windows32.Loader.Library.Options.loadLibraryAsDatafile
            #expect(flags.rawValue == DWORD(LOAD_LIBRARY_AS_DATAFILE))
        }

        @Test
        func `Options.loadWithAlteredSearchPath exists`() {
            let flags = Microsoft.Windows32.Loader.Library.Options.loadWithAlteredSearchPath
            #expect(flags.rawValue == DWORD(LOAD_WITH_ALTERED_SEARCH_PATH))
        }
    }

    extension Microsoft.Windows32.Loader.Test.Unit {
        @Test
        func `Handle is Equatable`() throws {
            let handle1 = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            let handle2 = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            defer {
                unsafe try? Microsoft.Windows32.Loader.Library.close(handle1)
                unsafe try? Microsoft.Windows32.Loader.Library.close(handle2)
            }

            unsafe #expect(handle1 == handle2)
        }

        @Test
        func `Handle rawValue is accessible`() throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            defer { unsafe try? Microsoft.Windows32.Loader.Library.close(handle) }

            _ = unsafe handle.rawValue
        }
    }

    extension Microsoft.Windows32.Loader.Test.Unit {
        @Test
        func `ErrorCode.moduleNotFound exists`() {
            let code = Microsoft.Windows32.Loader.ErrorCode.moduleNotFound
            #expect(code == DWORD(ERROR_MOD_NOT_FOUND))
        }

        @Test
        func `ErrorCode.procNotFound exists`() {
            let code = Microsoft.Windows32.Loader.ErrorCode.procNotFound
            #expect(code == DWORD(ERROR_PROC_NOT_FOUND))
        }

        @Test
        func `ErrorCode.badExeFormat exists`() {
            let code = Microsoft.Windows32.Loader.ErrorCode.badExeFormat
            #expect(code == DWORD(ERROR_BAD_EXE_FORMAT))
        }

        @Test
        func `ErrorCode.accessDenied exists`() {
            let code = Microsoft.Windows32.Loader.ErrorCode.accessDenied
            #expect(code == DWORD(ERROR_ACCESS_DENIED))
        }

        @Test
        func `ErrorCode.fileNotFound exists`() {
            let code = Microsoft.Windows32.Loader.ErrorCode.fileNotFound
            #expect(code == DWORD(ERROR_FILE_NOT_FOUND))
        }
    }

    extension Microsoft.Windows32.Loader.Test.EdgeCase {
        @Test
        func `open same library multiple times returns same handle`() throws {
            let handle1 = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            let handle2 = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")

            unsafe #expect(handle1 == handle2)

            unsafe try Microsoft.Windows32.Loader.Library.close(handle1)
            unsafe try Microsoft.Windows32.Loader.Library.close(handle2)
        }

        @Test
        func `lookup same symbol multiple times`() throws {
            let handle = unsafe try Microsoft.Windows32.Loader.Library.open(path: "kernel32.dll")
            defer { unsafe try? Microsoft.Windows32.Loader.Library.close(handle) }

            let symbol1 = unsafe try Microsoft.Windows32.Loader.Symbol.lookup(
                name: "GetLastError",
                in: .handle(handle)
            )
            let symbol2 = unsafe try Microsoft.Windows32.Loader.Symbol.lookup(
                name: "GetLastError",
                in: .handle(handle)
            )

            unsafe #expect(symbol1 == symbol2)
        }
    }

#endif
