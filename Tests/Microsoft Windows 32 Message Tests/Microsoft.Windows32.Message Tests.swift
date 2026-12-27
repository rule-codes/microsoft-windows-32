#if Message && os(Windows)
    import WinSDK
    import Testing

    import Microsoft_Windows_32_Message

    extension Microsoft.Windows32.Message {
        enum Test {
            @Suite struct Unit {}
            @Suite struct Integration {}
        }
    }

    extension Microsoft.Windows32.Message.Test.Integration {
        typealias Message = Microsoft.Windows32.Message

        @Test
        func `a loop reads a posted message and then the quit message`() throws {
            _ = Message.Queue.peek()

            try Message.Queue.post(.application, word: 7, long: UInt(bitPattern: -3))
            Message.Queue.quit(code: 5)

            var read: [Message] = []
            var quit: Message?
            while quit == nil {
                let message = try Message.Queue.get()
                if message.isQuit {
                    quit = message
                } else {
                    message.translate()
                    message.dispatch()
                    read.append(message)
                }
            }

            #expect(read.map(\.kind) == [.application])
            #expect(read.first?.word == 7)
            #expect(read.first?.long == UInt(bitPattern: -3))
            #expect(read.first?.window == 0)
            #expect(quit?.word == 5)
            #expect(Message.Queue.take() == nil)
        }

        @Test(.timeLimit(.minutes(1)))
        func `a wait ends on a posted message and times out on an empty queue`() throws {
            _ = Message.Queue.peek()
            while Message.Queue.take() != nil {}

            #expect(try Message.Queue.wait(timeout: .milliseconds(1), wake: .posted) == .timeout)

            try Message.Queue.post(.application, word: 1)
            #expect(try Message.Queue.wait(timeout: .zero) == .message)
            #expect(Message.Queue.peek()?.kind == .application)
            #expect(Message.Queue.take()?.word == 1)
            #expect(Message.Queue.take() == nil)
        }

        @Test(.timeLimit(.minutes(1)))
        func `a wait on a signaled wakeup ends as signaled`() throws {
            let handle = try unsafe #require(unsafe CreateEventW(nil, true, true, nil))
            let wakeup = Microsoft.Windows32.Kernel.Descriptor(_rawValue: UInt(bitPattern: handle))
            let result = try Message.Queue.wait(on: wakeup, timeout: .zero, wake: .posted)
            #expect(result == .signaled)
        }

        @Test(.timeLimit(.minutes(1)))
        func `one signal of an automatic event ends one wait`() throws {
            _ = Message.Queue.peek()
            while Message.Queue.take() != nil {}
            let event = try Microsoft.Windows32.Kernel.Event(reset: .automatic)
            try event.signal()

            #expect(try Message.Queue.wait(on: event, timeout: .zero, wake: .posted) == .signaled)
            #expect(try Message.Queue.wait(on: event, timeout: .zero, wake: .posted) == .timeout)
        }
    }

    extension Microsoft.Windows32.Message.Test.Integration {

        @Test(
            .timeLimit(.minutes(1)),
            arguments: [
                Duration.milliseconds(-500), .seconds(-1), Duration(attoseconds: .min), .nanoseconds(1),
            ]
        )
        func `a wait of less than a millisecond, or of less than nothing, times out`(timeout: Duration) throws {
            _ = Message.Queue.peek()
            while Message.Queue.take() != nil {}

            #expect(try Message.Queue.wait(timeout: timeout, wake: .posted) == .timeout)
        }

        @Test(
            .timeLimit(.minutes(1)),
            arguments: [
                Duration.seconds(9_223_372_036_854_775) + .milliseconds(900), .seconds(Int64.max),
                Duration(attoseconds: .max),
            ]
        )
        func `a wait with a very long timeout ends on a signal`(timeout: Duration) throws {
            let event = try Microsoft.Windows32.Kernel.Event(reset: .automatic)
            try event.signal()

            #expect(try Message.Queue.wait(on: event, timeout: timeout, wake: .posted) == .signaled)
        }

        @Test(.timeLimit(.minutes(1)))
        func `a timer message made by hand does not end the process`() async {
            await #expect(processExitsWith: .success) {
                Microsoft.Windows32.Message(kind: .init(rawValue: UInt32(WM_TIMER)), word: 1, long: 16).dispatch()
            }
        }
    }

    extension Microsoft.Windows32.Message.Test.Unit {
        @Test
        func `a message rebuilt from its fields keeps them`() {
            let message = Microsoft.Windows32.Message(kind: .user, word: 2, long: 3, time: 4)
            #expect(message.kind == .user)
            #expect(!message.isQuit)
            #expect(Microsoft.Windows32.Message(kind: .quit).isQuit)
        }
    }

#endif
