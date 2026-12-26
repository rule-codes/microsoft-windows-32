#if Kernel && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        public struct Work: ~Copyable, Sendable {
            private let word: UInt
            private let context: UInt
            private let cleanup: Cleanup?

            public init(
                on pool: borrowing Microsoft.Windows32.Kernel.Thread.Pool,
                in environment: Environment = .init(),
                _ body: @escaping @Sendable (borrowing Callback) -> Void
            ) throws(Microsoft.Windows32.Kernel.Thread.Pool.Error) {
                let context = unsafe UInt(bitPattern: Unmanaged.passRetained(Body(runsLong: environment.runsLong, body)).toOpaque())
                let target = pool.word
                var code: DWORD = 0
                let create: () -> UInt = {
                    unsafe environment.withRaw(pool: target) { raw in
                        let work = unsafe CreateThreadpoolWork(
                            { instance, context, _ in
                                guard let context = unsafe context else { return }
                                let body = unsafe Unmanaged<Body>.fromOpaque(context).takeUnretainedValue()
                                body.run(Callback(instance: UInt(bitPattern: instance), runsLong: body.runsLong))
                            },
                            UnsafeMutableRawPointer(bitPattern: context),
                            raw
                        )
                        if unsafe work == nil { code = GetLastError() }
                        return UInt(bitPattern: work)
                    }
                }
                let word: UInt? =
                    if let cleanup = environment.cleanup {
                        cleanup.use(create)
                    } else {
                        create()
                    }
                guard let word, word != 0 else {
                    if let body = unsafe UnsafeMutableRawPointer(bitPattern: context) {
                        unsafe Unmanaged<Body>.fromOpaque(body).release()
                    }
                    guard word != nil else { throw .closed }
                    throw .create(Error::Error(code: .win32(code)))
                }
                self.word = word
                self.context = context
                self.cleanup = environment.cleanup
            }

            deinit {
                let word = self.word
                let close: () -> Void = {
                    unsafe WaitForThreadpoolWorkCallbacks(OpaquePointer(bitPattern: word), true)
                    unsafe CloseThreadpoolWork(OpaquePointer(bitPattern: word))
                }
                if let cleanup {
                    _ = cleanup.use(close)
                } else {
                    close()
                }
                if let body = unsafe UnsafeMutableRawPointer(bitPattern: context) {
                    unsafe Unmanaged<Body>.fromOpaque(body).release()
                }
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool.Work {

        @discardableResult
        public func submit() -> Bool {
            used { unsafe SubmitThreadpoolWork(OpaquePointer(bitPattern: word)) }
        }

        public func wait() {
            used { unsafe WaitForThreadpoolWorkCallbacks(OpaquePointer(bitPattern: word), false) }
        }

        public func cancel() {
            used { unsafe WaitForThreadpoolWorkCallbacks(OpaquePointer(bitPattern: word), true) }
        }

        @discardableResult
        private func used(_ body: () -> Void) -> Bool {
            guard let cleanup else {
                body()
                return true
            }
            return cleanup.use(body) != nil
        }
    }

#endif
