#if Kernel && os(Windows)
    import Testing
    import WinSDK

    import Microsoft_Windows_32_Kernel
    import Microsoft_Windows_32_Kernel_Thread
    import Cardinal
    import Error
    import Synchronization

    @Suite
    struct `Windows.Kernel.Thread.Pool Tests` {}

    private final class Signal: Sendable {
        private let event: Microsoft.Windows32.Kernel.Event

        init(_ event: consuming Microsoft.Windows32.Kernel.Event) {
            self.event = event
        }

        func signal() {
            do throws(Microsoft.Windows32.Kernel.Event.Error) {
                try event.signal()
            } catch {
                preconditionFailure("\(error)")
            }
        }

        func wait() -> Bool {
            do throws(Microsoft.Windows32.Kernel.Event.Error) {
                return try event.wait(timeout: 10_000)
            } catch {
                preconditionFailure("\(error)")
            }
        }
    }

    private final class Count: Sendable {
        private let running = Atomic<Int>(0)
        private let highest = Atomic<Int>(0)
        private let done = Atomic<Int>(0)

        var peak: Int { highest.load(ordering: .sequentiallyConsistent) }
        var completed: Int { done.load(ordering: .sequentiallyConsistent) }

        func enter() -> Int {
            let now = running.add(1, ordering: .sequentiallyConsistent).newValue
            var seen = highest.load(ordering: .sequentiallyConsistent)
            while now > seen {
                let (exchanged, original) = highest.compareExchange(expected: seen, desired: now, ordering: .sequentiallyConsistent)
                if exchanged { break }
                seen = original
            }
            return now
        }

        func leave() {
            running.subtract(1, ordering: .sequentiallyConsistent)
            done.add(1, ordering: .sequentiallyConsistent)
        }

        func visit() {
            _ = enter()
            leave()
        }
    }

    extension `Windows.Kernel.Thread.Pool Tests` {
        typealias Pool = Microsoft.Windows32.Kernel.Thread.Pool

        @Test
        func `a private pool and the shared pool both run submitted work`() throws {
            let count = Count()
            let own = try Pool(limits: .init(least: 1, greatest: 2))
            let first = try Pool.Work(on: own) { _ in count.visit() }
            let second = try Pool.Work(on: .shared) { _ in count.visit() }
            for _ in 0..<500 {
                first.submit()
                second.submit()
            }
            first.wait()
            second.wait()
            #expect(count.completed == 1000)
        }

        @Test
        func `no more callbacks run at once than the greatest count`() throws {
            let count = Count()
            let full = try Signal(.init(reset: .manual))
            let pool = try Pool(limits: .init(least: 3, greatest: 3))
            let work = try Pool.Work(on: pool) { _ in
                if count.enter() == 3 { full.signal() }
                if full.wait() { count.leave() }
            }
            for _ in 0..<64 {
                work.submit()
            }
            work.wait()
            #expect(count.completed == 64)
            #expect(count.peak == 3)
        }

        @Test
        func `a cleanup group waits for its members and takes no work after it is closed`() throws {
            let count = Count()
            let pool = try Pool(limits: .init(least: 1, greatest: 2))
            let cleanup = try Pool.Cleanup()
            let environment = Pool.Environment(priority: .high, cleanup: cleanup)
            let work = try Pool.Work(on: pool, in: environment) { _ in count.visit() }
            for _ in 0..<100 {
                work.submit()
                try pool.submit(in: environment) { _ in count.visit() }
            }
            cleanup.close()
            #expect(count.completed == 200)
            let taken = work.submit()
            #expect(!taken)
            #expect(throws: Pool.Error.closed) {
                try pool.submit(in: environment) { _ in }
            }
        }

        @Test
        func `a cancelled cleanup group runs no pending callback and frees what it held`() throws {
            let pool = try Pool(limits: .init(least: 1, greatest: 1))
            let started = try Signal(.init(reset: .manual))
            let release = try Signal(.init(reset: .manual))
            let cleanup = try Pool.Cleanup()
            let environment = Pool.Environment(cleanup: cleanup)
            let count = Count()
            try pool.submit(in: environment) { _ in
                started.signal()
                _ = release.wait()
            }
            let blocked = started.wait()
            #expect(blocked)
            weak var held: Count?
            do {
                let owned = Count()
                held = owned
                try pool.submit(in: environment) { _ in
                    owned.visit()
                    count.visit()
                }
            }
            let releaser = try Pool.Work(on: .shared) { _ in
                Sleep(500)
                release.signal()
            }
            releaser.submit()
            cleanup.cancel()
            #expect(count.completed == 0)
            #expect(held == nil)
        }

        @Test
        func `a cancelled item never runs`() throws {
            let pool = try Pool(limits: .init(least: 1, greatest: 1))
            let started = try Signal(.init(reset: .manual))
            let release = try Signal(.init(reset: .manual))
            let count = Count()
            let blocker = try Pool.Work(on: pool) { _ in
                started.signal()
                _ = release.wait()
            }
            let cancelled = try Pool.Work(on: pool) { _ in count.visit() }
            blocker.submit()
            let blocked = started.wait()
            #expect(blocked)
            cancelled.submit()
            cancelled.cancel()
            release.signal()
            blocker.wait()
            cancelled.wait()
            #expect(count.completed == 0)
        }

        @Test
        func `a timer of the pool fires with a tolerance, and its callback sets it again`() throws {
            let fired = try Signal(.init(reset: .manual))
            let count = Count()
            let timer = try Pool.Timer(on: .shared) { firing in
                count.visit()
                if count.completed < 2 {
                    firing.schedule(after: .milliseconds(1))
                } else {
                    fired.signal()
                }
            }
            timer.schedule(after: .milliseconds(5), tolerance: .milliseconds(20))
            let done = fired.wait()
            #expect(done)
            timer.wait()
            #expect(count.completed == 2)
        }

        @Test
        func `a callback tells the pool that it may run long`() throws {
            let done = try Signal(.init(reset: .manual))
            let count = Count()
            let pool = try Pool(limits: .init(least: 1, greatest: 4))
            try pool.submit(in: .init(priority: .low, runsLong: true)) { callback in
                if callback.mayRunLong() { count.visit() }
                done.signal()
            }
            let ran = done.wait()
            #expect(ran)
            #expect(count.completed == 1)
        }

        @Test
        func `a callback that asks twice to run long gets the same answer`() throws {
            let done = try Signal(.init(reset: .manual))
            let count = Count()
            let pool = try Pool(limits: .init(least: 1, greatest: 4))
            try pool.submit { callback in
                let first = callback.mayRunLong()
                if callback.mayRunLong() == first { count.visit() }
                done.signal()
            }
            let ran = done.wait()
            #expect(ran)
            #expect(count.completed == 1)
        }
    }

    extension `Windows.Kernel.Thread.Pool Tests` {
        @Test(
            arguments: [
                (0, 0),
                (2, 1),
                (1, Cardinal(UInt(UInt32.max) + 1)),
            ] as [(Cardinal, Cardinal)]
        )
        func `limits that no pool can hold are refused`(least: Cardinal, greatest: Cardinal) {
            #expect(throws: Pool.Error.limit(Error::Error(code: .win32(DWORD(ERROR_INVALID_PARAMETER))))) {
                _ = try Pool.Limits(least: least, greatest: greatest)
            }
        }

        @Test
        func `a timer takes the longest delay, tolerance and period`() throws {
            let count = Count()
            let longest = Swift.Duration(attoseconds: .max)
            let timer = try Pool.Timer(on: .shared) { _ in count.visit() }
            timer.schedule(after: longest, tolerance: longest, period: longest)
            timer.cancel()
            #expect(count.completed == 0)
        }
    }
#endif
