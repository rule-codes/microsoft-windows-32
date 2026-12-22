#if Kernel
    public import Tagged

    extension Microsoft.Windows32.Kernel {

        public enum User: Sendable {}
    }

    extension Microsoft.Windows32.Kernel.User {

        public typealias ID = Tagged<Microsoft.Windows32.Kernel.User, UInt32>
    }

    extension Tagged where Tag == Microsoft.Windows32.Kernel.User, Underlying == UInt32 {

        public static var root: Self { Self(0) }
    }
#endif
