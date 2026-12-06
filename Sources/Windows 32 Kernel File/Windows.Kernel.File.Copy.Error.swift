#if File && os(Windows)
    extension Windows.`32`.Kernel.File.Copy {

        public enum Error: Swift.Error, Sendable, Equatable {

            case sourceNotFound

            case destinationExists

            case isDirectory

            case permissionDenied

            case clone(Windows.`32`.Kernel.File.Clone.Error)

            case unlink(Windows.`32`.Kernel.File.Delete.Error)

            case attributes(Windows.`32`.Kernel.File.Attributes.Error)

            case times(Windows.`32`.Kernel.File.Times.Error)

            case mkdir(Windows.`32`.Kernel.Directory.Create.Error)

            case rmdir(Windows.`32`.Kernel.Directory.Remove.Error)

            case operation(Swift.String)
        }
    }

    extension Windows.`32`.Kernel.File.Copy.Error {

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

    extension Windows.`32`.Kernel.File.Copy.Error: CustomStringConvertible {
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

    extension Windows.`32`.Kernel.File.Copy.Error {

        internal init(fromLastError code: Error::Error.Code) {
            switch code {
            case _ where code == .Windows.ERROR_FILE_NOT_FOUND,
                _ where code == .Windows.ERROR_PATH_NOT_FOUND:
                self = .sourceNotFound

            case _ where code == .Windows.ERROR_FILE_EXISTS,
                _ where code == .Windows.ERROR_ALREADY_EXISTS:
                self = .destinationExists

            case _ where code == .Windows.ERROR_ACCESS_DENIED:
                self = .permissionDenied

            default:
                self = .operation("CopyFileW failed: \(code)")
            }
        }
    }

#endif
