#if File && os(Windows)
    extension Microsoft.Windows32.Kernel.File.Copy {

        public enum Error: Swift.Error, Sendable, Equatable {

            case sourceNotFound

            case destinationExists

            case isDirectory

            case permissionDenied

            case clone(Microsoft.Windows32.Kernel.File.Clone.Error)

            case unlink(Microsoft.Windows32.Kernel.File.Delete.Error)

            case attributes(Microsoft.Windows32.Kernel.File.Attributes.Error)

            case times(Microsoft.Windows32.Kernel.File.Times.Error)

            case mkdir(Microsoft.Windows32.Kernel.Directory.Create.Error)

            case rmdir(Microsoft.Windows32.Kernel.Directory.Remove.Error)

            case operation(Swift.String)
        }
    }

    extension Microsoft.Windows32.Kernel.File.Copy.Error {

        public var isSourceNotFound: Bool {
            if case .sourceNotFound = self { return true }
            return false
        }

        public var isDestinationExists: Bool {
            if case .destinationExists = self { return true }
            return false
        }

        public var isDirectory: Bool {
            if case .isDirectory = self { return true }
            return false
        }

        public var isPermissionDenied: Bool {
            if case .permissionDenied = self { return true }
            return false
        }
    }

    extension Microsoft.Windows32.Kernel.File.Copy.Error: CustomStringConvertible {
        public var description: Swift.String {
            switch self {
            case .sourceNotFound: return "source not found"
            case .destinationExists: return "destination already exists"
            case .isDirectory: return "is a directory"
            case .permissionDenied: return "permission denied"
            case .clone(let e): return "clone: \(e)"
            case .unlink(let e): return "unlink: \(e)"
            case .attributes(let e): return "attributes: \(e)"
            case .times(let e): return "times: \(e)"
            case .mkdir(let e): return "mkdir: \(e)"
            case .rmdir(let e): return "rmdir: \(e)"
            case .operation(let s): return "operation failed: \(s)"
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Copy.Error {

        internal init(fromLastError code: Error::Error.Code) {
            switch code {
            case _ where code == .ERROR_FILE_NOT_FOUND,
                _ where code == .ERROR_PATH_NOT_FOUND:
                self = .sourceNotFound

            case _ where code == .ERROR_FILE_EXISTS,
                _ where code == .ERROR_ALREADY_EXISTS:
                self = .destinationExists

            case _ where code == .ERROR_ACCESS_DENIED:
                self = .permissionDenied

            default:
                self = .operation("CopyFileW failed: \(code)")
            }
        }
    }

    extension Microsoft.Windows32.Kernel.File.Copy.Error: Swift.Hashable {}

#endif
