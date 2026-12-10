#if IO && os(Windows)
    internal import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @frozen public struct Key: RawRepresentable, Sendable, Equatable, Hashable {
            public let rawValue: ULONG_PTR

            @inlinable
            public init(rawValue: ULONG_PTR) {
                self.rawValue = rawValue
            }
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key {

        @inlinable
        public init(_ id: ULONG_PTR) {
            self.init(rawValue: id)
        }

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public init(_ pointer: UnsafeRawPointer) {
            self.init(rawValue: ULONG_PTR(UInt(bitPattern: pointer)))
        }

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public init<T>(pointer: UnsafePointer<T>) {
            self.init(rawValue: ULONG_PTR(UInt(bitPattern: pointer)))
        }

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public init<T>(pointer: UnsafeMutablePointer<T>) {
            self.init(rawValue: ULONG_PTR(UInt(bitPattern: pointer)))
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key {

        public static let zero = Self(rawValue: 0)
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key: ExpressibleByIntegerLiteral {
        @inlinable
        public init(integerLiteral value: UInt) {
            self.init(rawValue: ULONG_PTR(value))
        }
    }

#endif
