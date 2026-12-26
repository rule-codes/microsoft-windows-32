#if Kernel && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Thread {

        public struct Pool: ~Copyable, Sendable {

            package let word: UInt

            package init(word: UInt) {
                self.word = word
            }

            deinit {
                guard word != 0 else { return }
                unsafe CloseThreadpool(OpaquePointer(bitPattern: word))
            }
        }
    }

    extension Microsoft.Windows32.Kernel.Thread.Pool {

        public static var shared: Self {
            Self(word: 0)
        }

        public init(limits: Limits) throws(Microsoft.Windows32.Kernel.Thread.Pool.Error) {
            guard let pool = unsafe CreateThreadpool(nil) else {
                throw .create(Error::Error(code: .win32(GetLastError())))
            }
            unsafe SetThreadpoolThreadMaximum(pool, limits.greatest)
            guard unsafe SetThreadpoolThreadMinimum(pool, limits.least) else {
                let error = Error::Error(code: .win32(GetLastError()))
                unsafe CloseThreadpool(pool)
                throw .limit(error)
            }
            self.init(word: UInt(bitPattern: pool))
        }

        public func submit(
            in environment: Environment = .init(),
            _ body: @escaping @Sendable (borrowing Callback) -> Void
        ) throws(Microsoft.Windows32.Kernel.Thread.Pool.Error) {
            let held = Body(cleanup: environment.cleanup, runsLong: environment.runsLong, body)
            let context = unsafe UInt(bitPattern: Unmanaged.passRetained(held).toOpaque())
            let target = word
            var code: DWORD = 0
            let accept: () -> Bool = {
                unsafe environment.withRaw(pool: target) { raw in
                    let accepted = unsafe TrySubmitThreadpoolCallback(
                        { instance, context in
                            guard let context = unsafe context else { return }
                            let body = unsafe Unmanaged<Body>.fromOpaque(context).takeRetainedValue()
                            body.cleanup?.claim(UInt(bitPattern: context))
                            body.run(Callback(instance: UInt(bitPattern: instance), runsLong: body.runsLong))
                        },
                        UnsafeMutableRawPointer(bitPattern: context),
                        raw
                    )
                    if !accepted { code = GetLastError() }
                    return accepted
                }
            }
            let accepted: Bool? =
                if let cleanup = environment.cleanup {
                    cleanup.use {
                        cleanup.expect(context)
                        let accepted = accept()
                        if !accepted { cleanup.claim(context) }
                        return accepted
                    }
                } else {
                    accept()
                }
            guard accepted == true else {
                if let body = unsafe UnsafeMutableRawPointer(bitPattern: context) {
                    unsafe Unmanaged<Body>.fromOpaque(body).release()
                }
                guard accepted != nil else { throw .closed }
                throw .submit(Error::Error(code: .win32(code)))
            }
        }
    }

#endif
