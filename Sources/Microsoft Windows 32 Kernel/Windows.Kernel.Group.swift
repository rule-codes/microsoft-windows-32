#if Kernel
    public import Tagged

    extension Microsoft.Windows32.Kernel {

        public enum Group: Sendable {}
    }

    extension Microsoft.Windows32.Kernel.Group {

        public typealias ID = Tagged<Microsoft.Windows32.Kernel.Group, UInt32>
    }

    extension Tagged where Tag == Microsoft.Windows32.Kernel.Group, Underlying == UInt32 {

        public static var root: Self { Self(0) }
    }
#endif
