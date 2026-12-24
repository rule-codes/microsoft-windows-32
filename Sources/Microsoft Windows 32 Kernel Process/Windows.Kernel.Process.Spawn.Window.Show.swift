#if File
    extension Microsoft.Windows32.Kernel.Process.Spawn.Window {

        public enum Show: Sendable, Equatable, Hashable {

            case hidden

            case normal

            case minimized

            case maximized

            case inactive
        }
    }
#endif
