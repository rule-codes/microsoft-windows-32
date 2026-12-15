#if IO && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Overlapped {

        public var status: Microsoft.Windows.`32`.Kernel.IO.Completion.Port.Dequeue.Status {
            let code = unsafe Int32(truncatingIfNeeded: raw.Internal)
            guard code < 0 else { return .ok }
            return .platform(Error::Error(code: .win32(UInt32(RtlNtStatusToDosError(code)))))
        }
    }
#endif
