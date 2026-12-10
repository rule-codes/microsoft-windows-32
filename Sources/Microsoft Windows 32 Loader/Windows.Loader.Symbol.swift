#if LoaderVocabulary && os(Windows)
    public import Loader_Vocabulary
    internal import WinSDK

    extension Microsoft.Windows.`32`.Loader.Symbol {

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the symbol's address, as GetProcAddress returns it, is the result.
        public static func lookup(
            name: String,
            in scope: Loader.Symbol.Scope
        ) throws(Loader.Error) -> UnsafeRawPointer {
            let procAddress: FARPROC?

            switch unsafe scope {
            case .handle(let handle):
                procAddress = name.withCString { namePtr in
                    unsafe WinSDK.GetProcAddress(
                        handle.rawValue.assumingMemoryBound(to: HINSTANCE__.self),
                        namePtr
                    )
                }

            case .default:

                procAddress =
                    if let mainHandle = unsafe Microsoft.Windows.`32`.Loader.Library.getHandle(moduleName: nil) {
                        name.withCString { namePtr in
                            unsafe WinSDK.GetProcAddress(
                                mainHandle.rawValue.assumingMemoryBound(to: HINSTANCE__.self),
                                namePtr
                            )
                        }
                    } else {
                        nil
                    }

            case .next:

                throw .symbol(
                    Loader.Message(ascii: "RTLD_NEXT equivalent not available on Windows")
                )
            }

            guard let procAddress else {
                throw .symbol(captureLastErrorMessage())
            }

            return unsafe unsafeBitCast(procAddress, to: UnsafeRawPointer.self)
        }

        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the symbol's address, as GetProcAddress returns it, is the result.
        public static func lookup(
            ordinal: UInt16,
            in handle: Loader.Library.Handle
        ) throws(Loader.Error) -> UnsafeRawPointer {

            let namePtr = unsafe UnsafePointer<CChar>(bitPattern: UInt(ordinal))
            let procAddress = unsafe WinSDK.GetProcAddress(
                handle.rawValue.assumingMemoryBound(to: HINSTANCE__.self),
                namePtr
            )

            guard let procAddress else {
                throw .symbol(captureLastErrorMessage())
            }

            return unsafe unsafeBitCast(procAddress, to: UnsafeRawPointer.self)
        }
    }

#endif
