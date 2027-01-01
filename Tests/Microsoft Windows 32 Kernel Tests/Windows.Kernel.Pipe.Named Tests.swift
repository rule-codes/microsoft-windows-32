#if Kernel && os(Windows)
    import WinSDK
    import Standard_Library_Extensions_Test_Support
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
    import Path
    import Clock
    import CPU
    import Memory

    extension Microsoft.Windows32.Kernel.Pipe.Named {
        enum Test {
            @Suite struct Unit {}
            @Suite struct EdgeCase {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    extension Microsoft.Windows32.Kernel.Pipe.Named.Test.Unit {
        @Test
        func `Pipe.Named namespace exists`() {
            _ = Microsoft.Windows32.Kernel.Pipe.Named.self
        }

        @Test
        func `Pipe.Named.OpenMode type exists`() {
            _ = Microsoft.Windows32.Kernel.Pipe.Named.OpenMode.self
        }

        @Test
        func `Pipe.Named.PipeMode type exists`() {
            _ = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.self
        }
    }

    extension Microsoft.Windows32.Kernel.Pipe.Named.Test.Unit {
        @Test
        func `OpenMode.accessDuplex exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.OpenMode.accessDuplex
            #expect(mode.rawValue == DWORD(PIPE_ACCESS_DUPLEX))
        }

        @Test
        func `OpenMode.accessInbound exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.OpenMode.accessInbound
            #expect(mode.rawValue == DWORD(PIPE_ACCESS_INBOUND))
        }

        @Test
        func `OpenMode.accessOutbound exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.OpenMode.accessOutbound
            #expect(mode.rawValue == DWORD(PIPE_ACCESS_OUTBOUND))
        }

        @Test
        func `OpenMode.overlapped exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.OpenMode.overlapped
            #expect(mode.rawValue == DWORD(FILE_FLAG_OVERLAPPED))
        }

        @Test
        func `OpenMode.writeThrough exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.OpenMode.writeThrough
            #expect(mode.rawValue == DWORD(FILE_FLAG_WRITE_THROUGH))
        }

        @Test
        func `OpenMode.firstPipeInstance exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.OpenMode.firstPipeInstance
            #expect(mode.rawValue == DWORD(FILE_FLAG_FIRST_PIPE_INSTANCE))
        }
    }

    extension Microsoft.Windows32.Kernel.Pipe.Named.Test.Unit {
        @Test
        func `PipeMode.typeByte exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.typeByte
            #expect(mode.rawValue == DWORD(PIPE_TYPE_BYTE))
        }

        @Test
        func `PipeMode.typeMessage exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.typeMessage
            #expect(mode.rawValue == DWORD(PIPE_TYPE_MESSAGE))
        }

        @Test
        func `PipeMode.readModeByte exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.readModeByte
            #expect(mode.rawValue == DWORD(PIPE_READMODE_BYTE))
        }

        @Test
        func `PipeMode.readModeMessage exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.readModeMessage
            #expect(mode.rawValue == DWORD(PIPE_READMODE_MESSAGE))
        }

        @Test
        func `PipeMode.wait exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.wait
            #expect(mode.rawValue == DWORD(PIPE_WAIT))
        }

        @Test
        func `PipeMode.noWait exists`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.noWait
            #expect(mode.rawValue == DWORD(PIPE_NOWAIT))
        }

        @Test
        func `PipeMode.defaultByte is combination`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.defaultByte
            #expect(mode.contains(.typeByte))
            #expect(mode.contains(.readModeByte))
            #expect(mode.contains(.wait))
        }

        @Test
        func `PipeMode.defaultMessage is combination`() {
            let mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.defaultMessage
            #expect(mode.contains(.typeMessage))
            #expect(mode.contains(.readModeMessage))
            #expect(mode.contains(.wait))
        }
    }

    extension Microsoft.Windows32.Kernel.Pipe.Named.Test.Integration {

        @Test(.hang)
        func `peek into a buffer of more than 4 GiB takes what there is`() throws {
            let made = Room(committed: true)
            guard let room = made else {
                Issue.record("Could not take memory: \(GetLastError())")
                return
            }
            var bytes = unsafe MutableRawSpan(_unsafeBytes: room.bytes)
            let data: [UInt8] = [1, 2, 3]
            let pipe = try Kernel.Pipe.pipe()
            _ = try Kernel.IO.Write.write(pipe.write, from: data.span.bytes)
            let peeked = Kernel.Pipe.Named.peek(pipe.read, into: &bytes)
            #expect(peeked?.read == 3)
            #expect(peeked?.available == 3)
            #expect(unsafe room.bytes[2] == 3)
        }
    }

    extension Microsoft.Windows32.Kernel.Pipe.Named.Test.EdgeCase {
        @Test
        func `OpenMode can be combined`() {
            var mode = Microsoft.Windows32.Kernel.Pipe.Named.OpenMode.accessDuplex
            mode.insert(.overlapped)
            #expect(mode.contains(.accessDuplex))
            #expect(mode.contains(.overlapped))
        }

        @Test
        func `PipeMode can be combined`() {
            var mode = Microsoft.Windows32.Kernel.Pipe.Named.PipeMode.typeByte
            mode.insert(.wait)
            #expect(mode.contains(.typeByte))
            #expect(mode.contains(.wait))
        }
    }

#endif
