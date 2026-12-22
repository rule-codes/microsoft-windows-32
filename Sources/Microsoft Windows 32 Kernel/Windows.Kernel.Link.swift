#if Kernel
    public import Cardinal
    public import Tagged

    extension Microsoft.Windows32.Kernel {

        public enum Link {}
    }

    extension Microsoft.Windows32.Kernel.Link {

        public typealias Count = Tagged<Microsoft.Windows32.Kernel.Link, Cardinal>
    }
#endif
