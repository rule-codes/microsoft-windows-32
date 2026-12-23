#if Kernel
    extension Microsoft.Windows32.Kernel.File {

        public struct Open {}
    }

    extension Microsoft.Windows32.Kernel.File.Open: Swift.Sendable {}
    extension Microsoft.Windows32.Kernel.File.Open: Swift.Equatable {}
    extension Microsoft.Windows32.Kernel.File.Open: Swift.Hashable {}
#endif
