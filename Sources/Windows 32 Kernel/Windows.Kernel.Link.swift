#if Kernel
    public import Cardinal
    public import Tagged

    extension Microsoft.Windows.`32`.Kernel {

        public enum Link {}
    }

    extension Microsoft.Windows.`32`.Kernel.Link {

        public typealias Count = Tagged<Microsoft.Windows.`32`.Kernel.Link, Cardinal>
    }
#endif
