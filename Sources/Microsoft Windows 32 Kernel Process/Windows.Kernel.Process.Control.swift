#if File && os(Windows)
    public import Cardinal
    internal import WinSDK

    extension Microsoft.Windows32.Kernel.Process {

        public static func resume(
            _ thread: borrowing Microsoft.Windows32.Kernel.Descriptor
        ) throws(Error) {
            guard let handle = unsafe HANDLE(bitPattern: thread._rawValue) else {
                throw .create(.win32(UInt32(ERROR_INVALID_HANDLE)))
            }
            guard unsafe ResumeThread(handle) != UInt32.max else {
                throw .create(.win32(GetLastError()))
            }
        }

        public static func terminate(
            _ process: borrowing Microsoft.Windows32.Kernel.Descriptor,
            code: UInt32
        ) throws(Error) {
            guard process.isValid, let handle = unsafe HANDLE(bitPattern: process._rawValue) else {
                throw .wait(.win32(UInt32(ERROR_INVALID_HANDLE)))
            }
            guard unsafe TerminateProcess(handle, code) else {
                throw .wait(.win32(GetLastError()))
            }
        }

        public static func wait(
            _ process: borrowing Microsoft.Windows32.Kernel.Descriptor,
            milliseconds: UInt32
        ) throws(Error) -> Bool {
            guard process.isValid, let handle = unsafe HANDLE(bitPattern: process._rawValue) else {
                throw .wait(.win32(UInt32(ERROR_INVALID_HANDLE)))
            }
            switch unsafe WaitForSingleObject(handle, milliseconds) {
            case DWORD(WAIT_OBJECT_0): return true
            case DWORD(WAIT_TIMEOUT): return false
            default: throw .wait(.win32(GetLastError()))
            }
        }

        public static func interrupt(group: UInt32) throws(Error) {
            guard GenerateConsoleCtrlEvent(DWORD(CTRL_BREAK_EVENT), group) else {
                throw .wait(.win32(GetLastError()))
            }
        }

        @discardableResult
        public static func close(windowsOf process: UInt32) -> Cardinal {
            var request = CloseRequest(process: process)
            withUnsafeMutablePointer(to: &request) { pointer in
                _ = unsafe EnumWindows(
                    { window, parameter in
                        guard let request = unsafe UnsafeMutablePointer<CloseRequest>(bitPattern: Int(parameter)) else {
                            return false
                        }
                        var owner: DWORD = 0
                        _ = unsafe GetWindowThreadProcessId(window, &owner)
                        if unsafe owner == request.pointee.process && PostMessageW(window, UINT(WM_CLOSE), 0, 0) {
                            unsafe request.pointee.posted += 1
                        }
                        return true
                    },
                    LPARAM(Int(bitPattern: pointer))
                )
            }
            return Cardinal(UInt(request.posted))
        }
    }

    private struct CloseRequest {
        let process: UInt32
        var posted = 0
    }
#endif
