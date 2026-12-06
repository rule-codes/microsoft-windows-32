#if File && os(Windows)
    extension Microsoft.Windows.`32`.Kernel.File {
        public enum Chown {}
    }

    extension Microsoft.Windows.`32`.Kernel.File.Chown {
        public static func chown(
            path: borrowing Path.Borrowed,
            uid: Microsoft.Windows.`32`.Kernel.User.ID,
            gid: Microsoft.Windows.`32`.Kernel.Group.ID
        ) throws(Error) {
            guard uid == .root && gid == .root else {
                throw .permission(.notPermitted)
            }
        }

        public static func lchown(
            path: borrowing Path.Borrowed,
            uid: Microsoft.Windows.`32`.Kernel.User.ID,
            gid: Microsoft.Windows.`32`.Kernel.Group.ID
        ) throws(Error) {
            guard uid == .root && gid == .root else {
                throw .permission(.notPermitted)
            }
        }

        public static func fchown(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            uid: Microsoft.Windows.`32`.Kernel.User.ID,
            gid: Microsoft.Windows.`32`.Kernel.Group.ID
        ) throws(Error) {
            guard uid == .root && gid == .root else {
                throw .permission(.notPermitted)
            }
        }
    }

#endif
