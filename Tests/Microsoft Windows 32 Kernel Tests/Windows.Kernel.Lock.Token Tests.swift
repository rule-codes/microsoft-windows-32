#if Clock
    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Lock
    import Clock
    import Testing
    #if os(Windows)
        import WinSDK
    #endif

    @Suite struct `Windows.Kernel.Lock.Token Tests` {
        @Test(arguments: [Microsoft.Windows32.Kernel.Lock.Acquire.try, .wait])
        func `no token is given for a lock that was not taken`(acquire: Microsoft.Windows32.Kernel.Lock.Acquire) {
            #expect(throws: Microsoft.Windows32.Kernel.Lock.Error.self) {
                _ = try Microsoft.Windows32.Kernel.Lock.Token(
                    descriptor: Microsoft.Windows32.Kernel.Descriptor.invalid,
                    kind: .shared,
                    acquire: acquire
                )
            }
        }

        @Test
        func `a token over an empty range can be released twice`() throws {
            var token = try Microsoft.Windows32.Kernel.Lock.Token(
                descriptor: Microsoft.Windows32.Kernel.Descriptor.invalid,
                range: .bytes(start: .init(4), end: .init(4)),
                kind: .exclusive
            )
            try token.release()
            try token.release()
        }

        #if os(Windows)
            @Test
            func `a token keeps others out until it is released`() throws {
                let path = "test_lock_token_\(GetCurrentProcessId()).tmp"
                defer { _ = path.withCString(encodedAs: UTF16.self) { unsafe DeleteFileW($0) } }
                func open() -> Microsoft.Windows32.Kernel.Descriptor {
                    let handle = path.withCString(encodedAs: UTF16.self) {
                        unsafe CreateFileW(
                            $0,
                            DWORD(GENERIC_READ) | DWORD(GENERIC_WRITE),
                            DWORD(FILE_SHARE_READ) | DWORD(FILE_SHARE_WRITE),
                            nil,
                            DWORD(OPEN_ALWAYS),
                            DWORD(FILE_ATTRIBUTE_NORMAL),
                            nil
                        )
                    }
                    return Microsoft.Windows32.Kernel.Descriptor(_rawValue: UInt(bitPattern: handle))
                }

                var held = try Microsoft.Windows32.Kernel.Lock.Token(descriptor: open(), kind: .exclusive)
                #expect(throws: Microsoft.Windows32.Kernel.Lock.Error.contention) {
                    _ = try Microsoft.Windows32.Kernel.Lock.Token(descriptor: open(), kind: .exclusive, acquire: .try)
                }
                try held.release()
                try held.release()
                var next = try Microsoft.Windows32.Kernel.Lock.Token(descriptor: open(), kind: .exclusive, acquire: .try)
                try next.release()
            }
        #endif

        @Test
        func `a deadline that has passed times out`() throws {
            #expect(throws: Microsoft.Windows32.Kernel.Lock.Error.timedOut) {
                _ = try Microsoft.Windows32.Kernel.Lock.Token(
                    descriptor: Microsoft.Windows32.Kernel.Descriptor.invalid,
                    kind: .shared,
                    acquire: .deadline(Clock.Continuous.Instant(offset: .zero))
                )
            }
        }

    }
#endif
