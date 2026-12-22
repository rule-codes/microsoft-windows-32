#if Environment
    import Microsoft_Windows_32_Kernel
    import Error
    import Microsoft_Windows_32_Kernel_Environment
    import Testing

    @Suite struct `Windows.Kernel.Environment.Error Tests` {
        @Test
        func `equal when the case and its value match`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Environment.Error.permission(.forbidden) == .permission(.forbidden))
            #expect(Microsoft.Windows32.Kernel.Environment.Error.permission(.forbidden) != .permission(.notPermitted))
            #expect(Microsoft.Windows32.Kernel.Environment.Error.invalid(.emptyName) == .invalid(.emptyName))
            #expect(Microsoft.Windows32.Kernel.Environment.Error.invalid(.emptyName) != .invalid(.nameContainsEquals))
            #expect(Microsoft.Windows32.Kernel.Environment.Error.platform(platform) == .platform(platform))
            #expect(Microsoft.Windows32.Kernel.Environment.Error.platform(platform) != .platform(Error::Error(code: .win32(6))))
            #expect(Microsoft.Windows32.Kernel.Environment.Error.permission(.forbidden) != .invalid(.emptyName))
        }

        @Test
        func `describes each wrapped error`() {
            let platform = Error::Error(code: .win32(5))
            #expect(Microsoft.Windows32.Kernel.Environment.Error.permission(.forbidden).description == "permission: permission denied")
            #expect(Microsoft.Windows32.Kernel.Environment.Error.invalid(.emptyName).description == "invalid: empty variable name")
            #expect(Microsoft.Windows32.Kernel.Environment.Error.platform(platform).description == "\(platform)")
        }

        @Test
        func `describes each invalid name`() {
            #expect(Microsoft.Windows32.Kernel.Environment.Error.Invalid.emptyName.description == "empty variable name")
            #expect(Microsoft.Windows32.Kernel.Environment.Error.Invalid.nameContainsEquals.description == "variable name contains '='")
        }

    }
#endif
