#if os(Windows)
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Identity.UUID {

        public enum Letters: Sendable, Equatable {

            case lower

            case upper
        }
    }

#endif
