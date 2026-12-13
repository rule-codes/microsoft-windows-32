#if Message && os(Windows)
    public import Microsoft_Windows_32

    extension Microsoft.Windows.`32`.Message {

        public enum Wait {}
    }

#endif
