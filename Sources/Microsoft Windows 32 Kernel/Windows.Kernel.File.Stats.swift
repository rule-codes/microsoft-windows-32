#if Kernel
    extension Microsoft.Windows.`32`.Kernel.File {

        public struct Stats: Sendable, Equatable {

            public let size: Microsoft.Windows.`32`.Kernel.File.Size

            public let type: Kind

            public let permissions: Microsoft.Windows.`32`.Kernel.File.Permissions

            public let uid: Microsoft.Windows.`32`.Kernel.User.ID

            public let gid: Microsoft.Windows.`32`.Kernel.Group.ID

            public let inode: Microsoft.Windows.`32`.Kernel.Inode

            public let device: Microsoft.Windows.`32`.Kernel.Device

            public let linkCount: Microsoft.Windows.`32`.Kernel.Link.Count

            public let accessTime: Time::Time.Instant

            public let modificationTime: Time::Time.Instant

            public let changeTime: Time::Time.Instant

            @inlinable
            public init(
                size: Microsoft.Windows.`32`.Kernel.File.Size,
                type: Kind,
                permissions: Microsoft.Windows.`32`.Kernel.File.Permissions,
                uid: Microsoft.Windows.`32`.Kernel.User.ID,
                gid: Microsoft.Windows.`32`.Kernel.Group.ID,
                inode: Microsoft.Windows.`32`.Kernel.Inode,
                device: Microsoft.Windows.`32`.Kernel.Device,
                linkCount: Microsoft.Windows.`32`.Kernel.Link.Count,
                accessTime: Time::Time.Instant,
                modificationTime: Time::Time.Instant,
                changeTime: Time::Time.Instant
            ) {
                self.size = size
                self.type = type
                self.permissions = permissions
                self.uid = uid
                self.gid = gid
                self.inode = inode
                self.device = device
                self.linkCount = linkCount
                self.accessTime = accessTime
                self.modificationTime = modificationTime
                self.changeTime = changeTime
            }
        }
    }
#endif
