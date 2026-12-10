#if IO && os(Windows)
    public import Error
    public import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port {

        @frozen public enum Dequeue {}
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Dequeue {

        @inlinable
        package static func single(
            _ port: UInt,
            timeout: UInt32
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error) -> Item {
            var bytes: DWORD = 0
            var key: ULONG_PTR = 0
            var overlapped: LPOVERLAPPED? = nil

            let ok = unsafe GetQueuedCompletionStatus(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: port),
                &bytes,
                &key,
                &overlapped,
                DWORD(timeout)
            )

            @unsafe
            func toOverlapped(
                _ raw: LPOVERLAPPED?
            ) -> UnsafeMutablePointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped>? {
                guard let raw = unsafe raw else { return nil }
                return unsafe UnsafeMutableRawPointer(raw)
                    .assumingMemoryBound(to: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped.self)
            }

            if ok {
                return unsafe Item(
                    bytes: UInt32(bytes),
                    key: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key(rawValue: key),
                    overlapped: toOverlapped(overlapped),
                    status: .ok
                )
            }

            let error = GetLastError()

            if error == WAIT_TIMEOUT {
                throw .timeout
            }

            let overlappedPtr = unsafe overlapped
            if unsafe overlappedPtr != nil {

                return unsafe Item(
                    bytes: UInt32(bytes),
                    key: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Key(rawValue: key),
                    overlapped: toOverlapped(overlapped),
                    status: .platform(Error::Error(code: .win32(error)))
                )
            }

            throw .dequeue(.win32(error))
        }

        @unsafe
        @inlinable
        package static func batch(
            _ port: UInt,
            entries: UnsafeMutableBufferPointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Entry>,
            timeout: UInt32
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error) -> Int {
            guard let base = entries.baseAddress else { return 0 }

            let rawBase = unsafe UnsafeMutableRawPointer(base)
                .assumingMemoryBound(to: OVERLAPPED_ENTRY.self)

            var removed: ULONG = 0
            let result = unsafe GetQueuedCompletionStatusEx(
                Microsoft.Windows.`32`.Kernel.Descriptor.handle(from: port),
                rawBase,
                ULONG(entries.count),
                &removed,
                DWORD(timeout),
                false
            )

            if !result {
                let error = GetLastError()
                if error == WAIT_TIMEOUT {
                    return 0
                }
                throw .dequeue(.win32(UInt32(error)))
            }

            return Int(removed)
        }
    }

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Dequeue {

        @inlinable
        public static func single(
            _ port: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            timeout: UInt32
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error) -> Item {
            try single(port._rawValue, timeout: timeout)
        }

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the pointer is the Win32 call's own argument or result; this target is the system-call layer, and the layer above gives the safe forms.
        public static func batch(
            _ port: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            entries: UnsafeMutableBufferPointer<Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Entry>,
            timeout: UInt32
        ) throws(Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Error) -> Cardinal {
            Cardinal(UInt(try unsafe batch(port._rawValue, entries: entries, timeout: timeout)))
        }
    }

#endif
