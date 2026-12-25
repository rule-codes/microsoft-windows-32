#if StandardLibraryExtensions && os(Windows)
    internal import Error
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Socket {

        public enum Poll {}
    }

    extension Microsoft.Windows32.Kernel.Socket.Poll {

        public static func wait(
            for events: Events,
            on socket: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            orReadable other: borrowing Microsoft.Windows32.Kernel.Socket.Descriptor,
            timeout: Duration?
        ) throws(Microsoft.Windows32.Kernel.Socket.Error) -> (socket: Events, other: Events) {
            var polled = [
                WSAPOLLFD(fd: SOCKET(socket._rawValue), events: Int16(events), revents: 0),
                WSAPOLLFD(fd: SOCKET(other._rawValue), events: Int16(Events.readable), revents: 0),
            ]
            let result = unsafe WSAPoll(&polled, 2, milliseconds(timeout))
            guard result >= 0 else {
                throw .platform(Error::Error(code: captureLastSocketError()))
            }
            return (Events(rawValue: polled[0].revents), Events(rawValue: polled[1].revents))
        }

        private static func milliseconds(_ timeout: Duration?) -> Int32 {
            guard let timeout else { return -1 }
            guard timeout > .zero else { return 0 }
            guard timeout < .seconds(86_400) else { return 86_400_000 }
            let (seconds, attoseconds) = timeout.components
            return Int32(seconds * 1000 + (attoseconds + 999_999_999_999_999) / 1_000_000_000_000_000)
        }
    }
#endif
