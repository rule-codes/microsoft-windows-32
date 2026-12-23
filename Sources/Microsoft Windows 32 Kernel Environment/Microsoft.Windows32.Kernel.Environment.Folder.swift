#if Environment && os(Windows)
    public import Path
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Environment {

        public enum Folder: Sendable, Hashable, CaseIterable {
            case profile
            case roaming
            case local
            case documents
            case downloads
            case desktop
        }
    }

    extension Microsoft.Windows32.Kernel.Environment.Folder {

        private var identifier: KNOWNFOLDERID {
            switch self {
            case .profile: FOLDERID_Profile
            case .roaming: FOLDERID_RoamingAppData
            case .local: FOLDERID_LocalAppData
            case .documents: FOLDERID_Documents
            case .downloads: FOLDERID_Downloads
            case .desktop: FOLDERID_Desktop
            }
        }

        public var path: Path::Path? {
            var folder = identifier
            var text: PWSTR?
            let result = unsafe SHGetKnownFolderPath(&folder, DWORD(KF_FLAG_DONT_VERIFY.rawValue), nil, &text)
            defer { unsafe CoTaskMemFree(text) }
            guard result >= 0, let text = unsafe text else { return nil }
            do {
                return try Path::Path(validating: unsafe Swift.String(decodingCString: text, as: UTF16.self))
            } catch {
                return nil
            }
        }
    }

#endif
