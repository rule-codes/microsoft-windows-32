#if File && os(Windows)
    extension Windows.`32`.Kernel.File {
        public enum Chown {}
    }

    extension Windows.`32`.Kernel.File.Chown {
        public static func chown(
            path: borrowing Path.Borrowed,
            uid: Windows.`32`.Kernel.User.ID,
            gid: Windows.`32`.Kernel.Group.ID
        ) throws(Error) {
            guard uid == .root && gid == .root else {
                throw .permission(.notPermitted)
            }
        }

        public static func lchown(
            path: borrowing Path.Borrowed,
            uid: Windows.`32`.Kernel.User.ID,
            gid: Windows.`32`.Kernel.Group.ID
        ) throws(Error) {
            guard uid == .root && gid == .root else {
                throw .permission(.notPermitted)
            }
        }

        public static func fchown(
            _ descriptor: borrowing Windows.`32`.Kernel.Descriptor,
            uid: Windows.`32`.Kernel.User.ID,
            gid: Windows.`32`.Kernel.Group.ID
        ) throws(Error) {
            guard uid == .root && gid == .root else {
                throw .permission(.notPermitted)
            }
        }
    }

#endif
