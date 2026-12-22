#if Kernel && os(Windows)
    import WinSDK
    import Testing

    @testable import Microsoft_Windows_32_Kernel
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
    import Error

    extension Microsoft.Windows32.Kernel.Socket.Error {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Error.Test.Unit {
        @Test
        func `Error type exists`() {
            let _: Microsoft.Windows32.Kernel.Socket.Error.Type = Microsoft.Windows32.Kernel.Socket.Error.self
        }

        @Test
        func `platform case exists`() {
            let platformError = Error::Error(code: .win32(999))
            let error = Microsoft.Windows32.Kernel.Socket.Error.platform(platformError)
            if case .platform(let e) = error {
                #expect(e == platformError)
            } else {
                Issue.record("Expected .platform case")
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Error.Test.Unit {
        @Test
        func `Error conforms to Swift.Error`() {
            let error: any Swift.Error = Microsoft.Windows32.Kernel.Socket.Error.platform(
                Error::Error(code: .win32(1))
            )
            #expect(error is Microsoft.Windows32.Kernel.Socket.Error)
        }

        @Test
        func `Error is Sendable`() {
            let value: any Sendable = Microsoft.Windows32.Kernel.Socket.Error.platform(
                Error::Error(code: .win32(1))
            )
            #expect(value is Microsoft.Windows32.Kernel.Socket.Error)
        }

        @Test
        func `Error is Equatable`() {
            let a = Microsoft.Windows32.Kernel.Socket.Error.platform(
                Error::Error(code: .win32(1))
            )
            let b = Microsoft.Windows32.Kernel.Socket.Error.platform(
                Error::Error(code: .win32(1))
            )
            let c = Microsoft.Windows32.Kernel.Socket.Error.platform(
                Error::Error(code: .win32(2))
            )
            #expect(a == b)
            #expect(a != c)
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Error.Test.Unit {
        @Test
        func `platform error description is non-empty`() {
            let error = Microsoft.Windows32.Kernel.Socket.Error.platform(
                Error::Error(code: .win32(42))
            )
            #expect(!error.description.isEmpty)
        }
    }

    extension Microsoft.Windows32.Kernel.Socket.Error.Test.EdgeCase {
        @Test
        func `Same code platform errors are equal`() {
            let code = Error::Error.Code.win32(42)
            #expect(
                Microsoft.Windows32.Kernel.Socket.Error.platform(Error::Error(code: code))
                    == Microsoft.Windows32.Kernel.Socket.Error.platform(Error::Error(code: code))
            )
        }

        @Test
        func `Different code platform errors are not equal`() {
            #expect(
                Microsoft.Windows32.Kernel.Socket.Error.platform(Error::Error(code: .win32(1)))
                    != Microsoft.Windows32.Kernel.Socket.Error.platform(
                        Error::Error(code: .win32(2))
                    )
            )
        }
    }

#endif

#if Kernel
    import Microsoft_Windows_32_Kernel
    import Error
    import Testing

    @Suite struct `Windows.Kernel.Socket.Error Tests` {
        @Test
        func `equal when the case and its value match`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Socket.Error.platform(platform) == .platform(platform))
            #expect(Microsoft.Windows32.Kernel.Socket.Error.platform(platform) != .platform(Error::Error(code: .win32(6))))
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Socket.Error.platform(platform).description == "\(platform)")
        }

    }
#endif
