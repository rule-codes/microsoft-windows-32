#if Kernel
    extension Microsoft.Windows32.Kernel.File {

        public struct Stats: Sendable, Equatable {

            public let size: Microsoft.Windows32.Kernel.File.Size

            public let type: Kind

            public let permissions: Microsoft.Windows32.Kernel.File.Permissions

            public let uid: Microsoft.Windows32.Kernel.User.ID

            public let gid: Microsoft.Windows32.Kernel.Group.ID

            public let inode: Microsoft.Windows32.Kernel.Inode

            public let device: Microsoft.Windows32.Kernel.Device

            public let linkCount: Microsoft.Windows32.Kernel.Link.Count

            public let accessTime: Time::Time.Instant

            public let modificationTime: Time::Time.Instant

            public let changeTime: Time::Time.Instant

            @inlinable
            public init(
                size: Microsoft.Windows32.Kernel.File.Size,
                type: Kind,
                permissions: Microsoft.Windows32.Kernel.File.Permissions,
                uid: Microsoft.Windows32.Kernel.User.ID,
                gid: Microsoft.Windows32.Kernel.Group.ID,
                inode: Microsoft.Windows32.Kernel.Inode,
                device: Microsoft.Windows32.Kernel.Device,
                linkCount: Microsoft.Windows32.Kernel.Link.Count,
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

    extension Microsoft.Windows32.Kernel.File.Stats: Swift.Hashable {}
#endif
