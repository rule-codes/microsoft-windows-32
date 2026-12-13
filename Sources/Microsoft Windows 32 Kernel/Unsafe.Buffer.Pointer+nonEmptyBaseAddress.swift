#if Kernel
    extension UnsafeBufferPointer {

        @inlinable
        package var nonEmptyBaseAddress: UnsafePointer<Element> {
            guard let base = baseAddress else {
                preconditionFailure("Buffer must not be empty")
            }
            return unsafe base
        }
    }

    extension UnsafeMutableBufferPointer {

        @inlinable
        package var nonEmptyBaseAddress: UnsafeMutablePointer<Element> {
            guard let base = baseAddress else {
                preconditionFailure("Buffer must not be empty")
            }
            return unsafe base
        }
    }

    extension UnsafeRawBufferPointer {

        @inlinable
        package var nonEmptyBaseAddress: UnsafeRawPointer {
            guard let base = baseAddress else {
                preconditionFailure("Buffer must not be empty")
            }
            return unsafe base
        }
    }
#endif
