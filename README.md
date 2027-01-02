# microsoft-windows-32

Not affiliated with or endorsed by Microsoft.

Use this package when your Swift code runs on Windows and needs to call the Win32 kernel directly: files, directories, environment, processes and jobs, threads, sockets, I/O completion ports, memory mapping, file locks, the console and loading DLLs, each with typed errors and handles that close themselves.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/microsoft-windows-32", branch: "main")`
- `.product(name: "Microsoft Windows 32", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Kernel", package: "microsoft-windows-32")`, which needs `traits: ["Kernel"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel Clock", package: "microsoft-windows-32")`, which needs `traits: ["Clock"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel Lock", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Kernel Console", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Kernel Directory", package: "microsoft-windows-32")`, which needs `traits: ["Directory"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel Environment", package: "microsoft-windows-32")`, which needs `traits: ["Environment"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel File", package: "microsoft-windows-32")`, which needs `traits: ["File"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel IO", package: "microsoft-windows-32")`, which needs `traits: ["IO"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel Terminal", package: "microsoft-windows-32")`, which needs `traits: ["Terminal"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel Memory Map", package: "microsoft-windows-32")`, which needs `traits: ["MemoryMap"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel Process", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Kernel Socket", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Kernel System", package: "microsoft-windows-32")`, which needs `traits: ["System"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Kernel Thread", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Kernel Time", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Identity", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Interop", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Loader", package: "microsoft-windows-32")`, which needs `traits: ["Loader"]` on the `.package` line
- `.product(name: "Microsoft Windows 32 Memory", package: "microsoft-windows-32")`
- `.product(name: "Microsoft Windows 32 Message", package: "microsoft-windows-32")`, which needs `traits: ["Message"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Microsoft Windows 32` (library)
- `Microsoft Windows 32 Kernel` (library)
- `Microsoft Windows 32 Kernel Clock` (library)
- `Microsoft Windows 32 Kernel Lock` (library)
- `Microsoft Windows 32 Kernel Console` (library)
- `Microsoft Windows 32 Kernel Directory` (library)
- `Microsoft Windows 32 Kernel Environment` (library)
- `Microsoft Windows 32 Kernel File` (library)
- `Microsoft Windows 32 Kernel IO` (library)
- `Microsoft Windows 32 Kernel Terminal` (library)
- `Microsoft Windows 32 Kernel Memory Map` (library)
- `Microsoft Windows 32 Kernel Process` (library)
- `Microsoft Windows 32 Kernel Socket` (library)
- `Microsoft Windows 32 Kernel System` (library)
- `Microsoft Windows 32 Kernel Thread` (library)
- `Microsoft Windows 32 Kernel Time` (library)
- `Microsoft Windows 32 Identity` (library)
- `Microsoft Windows 32 Interop` (library)
- `Microsoft Windows 32 Loader` (library)
- `Microsoft Windows 32 Memory` (library)
- `Microsoft Windows 32 Message` (library)

## Traits

- `Kernel`
- `Directory`
- `Clock`
- `File`
- `Environment`
- `IO`
- `Terminal`
- `MemoryMap`
- `StandardLibraryExtensions`
- `System`
- `Loader`
- `Message`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Microsoft_Windows_32

- `Microsoft.Windows32` (enum)

### Microsoft_Windows_32_Kernel

- `Microsoft.Windows32.Kernel` (enum)
- `Microsoft.Windows32.Kernel.Close` (enum)
- `Microsoft.Windows32.Kernel.Close.Error` (enum)
- `Microsoft.Windows32.Kernel.Descriptor` (struct)
- `Microsoft.Windows32.Kernel.Descriptor.Duplicate` (enum)
- `Microsoft.Windows32.Kernel.Descriptor.Duplicate.Error` (enum)
- `Microsoft.Windows32.Kernel.Descriptor.RawValue` (typealias)
- `Microsoft.Windows32.Kernel.Descriptor.Validity` (enum)
- `Microsoft.Windows32.Kernel.Descriptor.Validity.Error` (enum)
- `Microsoft.Windows32.Kernel.Descriptor.Validity.Error.Limit` (enum)
- `Microsoft.Windows32.Kernel.Device` (struct)
- `Microsoft.Windows32.Kernel.Directory` (enum)
- `Microsoft.Windows32.Kernel.Directory.Create` (enum)
- `Microsoft.Windows32.Kernel.Directory.Create.Error` (enum)
- `Microsoft.Windows32.Kernel.Directory.Entry` (struct)
- `Microsoft.Windows32.Kernel.Directory.Error` (enum)
- `Microsoft.Windows32.Kernel.Directory.Remove` (enum)
- `Microsoft.Windows32.Kernel.Directory.Remove.Error` (enum)
- `Microsoft.Windows32.Kernel.Directory.Working` (enum)
- `Microsoft.Windows32.Kernel.Directory.Working.Error` (enum)
- `Microsoft.Windows32.Kernel.File` (enum)
- `Microsoft.Windows32.Kernel.File.Clone` (enum)
- `Microsoft.Windows32.Kernel.File.Clone.Behavior` (enum)
- `Microsoft.Windows32.Kernel.File.Clone.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Clone.Error.Operation` (enum)
- `Microsoft.Windows32.Kernel.File.Clone.Error.Syscall` (enum)
- `Microsoft.Windows32.Kernel.File.Clone.Result` (enum)
- `Microsoft.Windows32.Kernel.File.Control` (enum)
- `Microsoft.Windows32.Kernel.File.Control.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Delete` (enum)
- `Microsoft.Windows32.Kernel.File.Delete.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Delta` (typealias)
- `Microsoft.Windows32.Kernel.File.Descriptor` (typealias)
- `Microsoft.Windows32.Kernel.File.Direct` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Error.Operation` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Error.Operation.Cache` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Error.Operation.Sector` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Mode` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Mode.Policy` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Mode.Resolved` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Requirements` (enum)
- `Microsoft.Windows32.Kernel.File.Direct.Requirements.Alignment` (struct)
- `Microsoft.Windows32.Kernel.File.Direct.Requirements.Reason` (enum)
- `Microsoft.Windows32.Kernel.File.Flush` (enum)
- `Microsoft.Windows32.Kernel.File.Flush.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Handle` (struct)
- `Microsoft.Windows32.Kernel.File.Handle.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Handle.Operation` (enum)
- `Microsoft.Windows32.Kernel.File.Move` (enum)
- `Microsoft.Windows32.Kernel.File.Move.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Offset` (typealias)
- `Microsoft.Windows32.Kernel.File.Open` (struct)
- `Microsoft.Windows32.Kernel.File.Open.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Open.Options` (struct)
- `Microsoft.Windows32.Kernel.File.Permissions` (struct)
- `Microsoft.Windows32.Kernel.File.Seek` (enum)
- `Microsoft.Windows32.Kernel.File.Seek.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Seek.Origin` (enum)
- `Microsoft.Windows32.Kernel.File.Size` (typealias)
- `Microsoft.Windows32.Kernel.File.Space` (enum)
- `Microsoft.Windows32.Kernel.File.Stats` (struct)
- `Microsoft.Windows32.Kernel.File.Stats.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Stats.Kind` (enum)
- `Microsoft.Windows32.Kernel.File.Stats.Kind.Device` (enum)
- `Microsoft.Windows32.Kernel.File.Stats.Kind.Link` (enum)
- `Microsoft.Windows32.Kernel.File.System` (enum)
- `Microsoft.Windows32.Kernel.File.System.Stats` (struct)
- `Microsoft.Windows32.Kernel.File.System.Stats.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Times` (enum)
- `Microsoft.Windows32.Kernel.File.Times.Error` (enum)
- `Microsoft.Windows32.Kernel.File.Times.Error.IO` (enum)
- `Microsoft.Windows32.Kernel.File.Times.Error.Path` (enum)
- `Microsoft.Windows32.Kernel.File.Times.Error.Permission` (enum)
- `Microsoft.Windows32.Kernel.Group` (enum)
- `Microsoft.Windows32.Kernel.Group.ID` (typealias)
- `Microsoft.Windows32.Kernel.IO` (enum)
- `Microsoft.Windows32.Kernel.IO.Blocking` (enum)
- `Microsoft.Windows32.Kernel.IO.Blocking.Error` (enum)
- `Microsoft.Windows32.Kernel.IO.Error` (enum)
- `Microsoft.Windows32.Kernel.IO.Read` (enum)
- `Microsoft.Windows32.Kernel.IO.Read.Error` (enum)
- `Microsoft.Windows32.Kernel.IO.Write` (enum)
- `Microsoft.Windows32.Kernel.IO.Write.Error` (enum)
- `Microsoft.Windows32.Kernel.Inode` (struct)
- `Microsoft.Windows32.Kernel.Link` (enum)
- `Microsoft.Windows32.Kernel.Link.Count` (typealias)
- `Microsoft.Windows32.Kernel.Link.Error` (enum)
- `Microsoft.Windows32.Kernel.Link.Symbolic` (enum)
- `Microsoft.Windows32.Kernel.Link.Symbolic.Error` (enum)
- `Microsoft.Windows32.Kernel.Lock` (enum)
- `Microsoft.Windows32.Kernel.Lock.Acquire` (enum)
- `Microsoft.Windows32.Kernel.Lock.Error` (enum)
- `Microsoft.Windows32.Kernel.Lock.Immediate` (enum)
- `Microsoft.Windows32.Kernel.Lock.Kind` (enum)
- `Microsoft.Windows32.Kernel.Lock.Range` (enum)
- `Microsoft.Windows32.Kernel.Permission` (enum)
- `Microsoft.Windows32.Kernel.Permission.Error` (enum)
- `Microsoft.Windows32.Kernel.Pipe` (enum)
- `Microsoft.Windows32.Kernel.Pipe.Error` (enum)
- `Microsoft.Windows32.Kernel.Socket` (enum)
- `Microsoft.Windows32.Kernel.Socket.Backlog` (struct)
- `Microsoft.Windows32.Kernel.Socket.Error` (enum)
- `Microsoft.Windows32.Kernel.Socket.Shutdown` (enum)
- `Microsoft.Windows32.Kernel.Socket.Shutdown.Error` (enum)
- `Microsoft.Windows32.Kernel.Socket.Shutdown.How` (enum)
- `Microsoft.Windows32.Kernel.Storage` (enum)
- `Microsoft.Windows32.Kernel.Storage.Error` (enum)
- `Microsoft.Windows32.Kernel.User` (enum)
- `Microsoft.Windows32.Kernel.User.ID` (typealias)

### Microsoft_Windows_32_Kernel_Environment

- `Microsoft.Windows32.Kernel.Environment` (enum)
- `Microsoft.Windows32.Kernel.Environment.Error` (enum)
- `Microsoft.Windows32.Kernel.Environment.Error.Invalid` (enum)

### Microsoft_Windows_32_Kernel_File

- `Microsoft.Windows32.File` (enum)
- `Microsoft.Windows32.Kernel.File.Open.Mode` (struct)
- `Microsoft.Windows32.Kernel.Pipe.Descriptors` (typealias)
- `Microsoft.Windows32.Kernel.Pipe.End` (enum)

### Microsoft_Windows_32_Kernel_Lock

- `Microsoft.Windows32.Kernel.Lock.Token` (struct)

### Microsoft_Windows_32_Kernel_Process

- `Microsoft.Windows32.Kernel.Process` (enum)
- `Microsoft.Windows32.Kernel.Process.Error` (enum)
- `Microsoft.Windows32.Kernel.Process.ID` (struct)
- `Microsoft.Windows32.Kernel.Process.Spawn` (enum)
- `Microsoft.Windows32.Kernel.Process.Spawn.Actions` (struct)
- `Microsoft.Windows32.Kernel.Process.Spawn.Console` (enum)
- `Microsoft.Windows32.Kernel.Process.Spawn.Credentials` (struct)
- `Microsoft.Windows32.Kernel.Process.Spawn.Credentials.Accounts` (enum)
- `Microsoft.Windows32.Kernel.Process.Spawn.Options` (struct)
- `Microsoft.Windows32.Kernel.Process.Spawn.Password` (struct)
- `Microsoft.Windows32.Kernel.Process.Spawn.Result` (struct)
- `Microsoft.Windows32.Kernel.Process.Spawn.Window` (struct)
- `Microsoft.Windows32.Kernel.Process.Spawn.Window.Show` (enum)

### Microsoft_Windows_32_Loader

- `Microsoft.Windows32.Loader` (typealias)

### Microsoft_Windows_32_Memory

- `Microsoft.Windows32.Memory` (enum)
- `Microsoft.Windows32.Memory.Allocation` (enum)
- `Microsoft.Windows32.Memory.Allocation.Statistics` (struct)
