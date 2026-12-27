// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "microsoft-windows-32",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Microsoft Windows 32", targets: ["Microsoft Windows 32"]),

        .library(
            name: "Microsoft Windows 32 Kernel",
            targets: ["Microsoft Windows 32 Kernel"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Clock",
            targets: ["Microsoft Windows 32 Kernel Clock"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Lock",
            targets: ["Microsoft Windows 32 Kernel Lock"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Console",
            targets: ["Microsoft Windows 32 Kernel Console"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Directory",
            targets: ["Microsoft Windows 32 Kernel Directory"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Environment",
            targets: ["Microsoft Windows 32 Kernel Environment"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel File",
            targets: ["Microsoft Windows 32 Kernel File"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel IO",
            targets: ["Microsoft Windows 32 Kernel IO"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Terminal",
            targets: ["Microsoft Windows 32 Kernel Terminal"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Memory Map",
            targets: ["Microsoft Windows 32 Kernel Memory Map"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Process",
            targets: ["Microsoft Windows 32 Kernel Process"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Socket",
            targets: ["Microsoft Windows 32 Kernel Socket"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel System",
            targets: ["Microsoft Windows 32 Kernel System"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Thread",
            targets: ["Microsoft Windows 32 Kernel Thread"]
        ),
        .library(
            name: "Microsoft Windows 32 Kernel Time",
            targets: ["Microsoft Windows 32 Kernel Time"]
        ),

        .library(
            name: "Microsoft Windows 32 Identity",
            targets: ["Microsoft Windows 32 Identity"]
        ),
        .library(
            name: "Microsoft Windows 32 Interop",
            targets: ["Microsoft Windows 32 Interop"]
        ),
        .library(
            name: "Microsoft Windows 32 Loader",
            targets: ["Microsoft Windows 32 Loader"]
        ),
        .library(
            name: "Microsoft Windows 32 Memory",
            targets: ["Microsoft Windows 32 Memory"]
        ),
        .library(
            name: "Microsoft Windows 32 Message",
            targets: ["Microsoft Windows 32 Message"]
        ),

    ],
    traits: [
        .trait(name: "Kernel", description: "Microsoft Windows 32 Kernel: handles, errors, files, consoles and threads"),
        .trait(name: "Directory", description: "Microsoft Windows 32 Kernel Directory: directories and the working directory", enabledTraits: ["Kernel"]),
        .trait(name: "Clock", description: "Microsoft Windows 32 Kernel Clock, Lock and Time, and the timed wait of a thread's condition", enabledTraits: ["Kernel"]),
        .trait(name: "File", description: "Microsoft Windows 32 Kernel File and Process: files, their blocking reads and writes, links, pipes and processes", enabledTraits: ["Kernel"]),
        .trait(name: "Environment", description: "Microsoft Windows 32 Kernel Environment", enabledTraits: ["Kernel"]),
        .trait(name: "IO", description: "Microsoft Windows 32 Kernel IO: completion ports", enabledTraits: ["Kernel"]),
        .trait(name: "Terminal", description: "Microsoft Windows 32 Kernel Terminal", enabledTraits: ["Kernel", "File"]),
        .trait(name: "MemoryMap", description: "Microsoft Windows 32 Kernel Memory Map", enabledTraits: ["Kernel"]),
        .trait(name: "StandardLibraryExtensions", description: "Microsoft Windows 32 Kernel Socket; with IO also its overlapped calls through a completion port", enabledTraits: ["Kernel"]),
        .trait(name: "System", description: "Microsoft Windows 32 Kernel System", enabledTraits: ["Kernel"]),
        .trait(name: "Loader", description: "Microsoft Windows 32 Loader"),
        .trait(name: "Message", description: "Microsoft Windows 32 Message: a thread's message queue and its loop", enabledTraits: ["Kernel"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/microsoft-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["Lock", "Map", "Shared", "Cursor", "MemorySmall", "MemoryAllocatorArena", "MemoryInline"]),
        .package(
            url: "https://github.com/rule-codes/clock",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/loader",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/sequence",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/error",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/random",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/path",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cpu",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(
            url: "https://github.com/rule-codes/byte",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/space",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/terminal",
            branch: "main",
            traits: ["Error", "Input"]
        ),
        .package(
            url: "https://github.com/rule-codes/pair",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/tagged",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/cardinal",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/string",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-768",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/ietf-rfc-791",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/product",
            branch: "main",
            traits: ["Macro"]
        ),
    ],
    targets: [

        .target(
            name: "Microsoft Windows 32",
            dependencies: [
                .product(name: "Microsoft", package: "microsoft-publications")
            ]
        ),
        .target(
            name: "Windows Memory Shims",
            dependencies: []
        ),

        .target(
            name: "Microsoft Windows 32 Kernel",
            dependencies: [
                .product(name: "String", package: "string"),
                .target(name: "Microsoft Windows 32"),
                .product(name: "Error", package: "error"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Path", package: "path"),
                .product(name: "Time", package: "time"),
                .product(name: "Space", package: "space"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(
                    name: "Memory Allocation",
                    package: "memory"
                ),
                .product(name: "Clock", package: "clock"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Clock",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .product(name: "Clock", package: "clock", condition: .when(traits: ["Clock"])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Lock",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .target(name: "Microsoft Windows 32 Kernel Clock"),
                .product(name: "Clock", package: "clock", condition: .when(traits: ["Clock"])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Console",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel")
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Directory",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .product(name: "String", package: "string", condition: .when(traits: ["Directory"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Directory"])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Environment",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .product(name: "Sequence", package: "sequence", condition: .when(traits: ["Environment"])),
                .product(name: "String", package: "string", condition: .when(traits: ["Environment"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Environment"])),
                .product(name: "Error", package: "error", condition: .when(traits: ["Environment"])),
            ],
            linkerSettings: [
                .linkedLibrary("Shell32", .when(platforms: [.windows])),
                .linkedLibrary("Ole32", .when(platforms: [.windows])),
                .linkedLibrary("uuid", .when(platforms: [.windows])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel File",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .product(name: "Path", package: "path"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Pair", package: "pair"),
                .product(name: "String", package: "string"),
                .product(name: "Random", package: "random"),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Error", package: "error"),
                .target(name: "Microsoft Windows 32"),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel IO",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .product(name: "Error", package: "error", condition: .when(platforms: [.windows], traits: ["IO"])),
            ],
            linkerSettings: [
                .linkedLibrary("ntdll", .when(platforms: [.windows]))
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Terminal",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .target(name: "Microsoft Windows 32 Kernel Console"),
                .target(name: "Microsoft Windows 32 Kernel File"),
                .product(name: "Error", package: "error", condition: .when(traits: ["Terminal"])),
                .product(name: "Terminal", package: "terminal", condition: .when(traits: ["Terminal"])),
                .product(name: "Terminal Error", package: "terminal", condition: .when(traits: ["Terminal"])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Memory Map",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .product(
                    name: "Memory Allocation",
                    package: "memory",
                    condition: .when(traits: ["MemoryMap"])
                ),
                .product(name: "Space", package: "space", condition: .when(traits: ["MemoryMap"])),
                .product(name: "Error", package: "error", condition: .when(platforms: [.windows], traits: ["MemoryMap"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["MemoryMap"])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Process",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .target(name: "Microsoft Windows 32 Kernel File"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Path", package: "path", condition: .when(platforms: [.windows])),
                .product(name: "Product Macro", package: "product"),
            ],
            linkerSettings: [
                .linkedLibrary("Advapi32", .when(platforms: [.windows])),
                .linkedLibrary("User32", .when(platforms: [.windows])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Socket",
            dependencies: [
                .product(name: "Byte", package: "byte", condition: .when(traits: ["StandardLibraryExtensions"])),
                .product(name: "IETF RFC 768", package: "ietf-rfc-768", condition: .when(traits: ["StandardLibraryExtensions"])),
                .product(name: "IETF RFC 791", package: "ietf-rfc-791", condition: .when(traits: ["StandardLibraryExtensions"])),
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions", condition: .when(traits: ["StandardLibraryExtensions"])),
                .target(name: "Microsoft Windows 32 Kernel"),
                .target(name: "Microsoft Windows 32 Kernel IO"),
                .product(name: "Error", package: "error", condition: .when(platforms: [.windows], traits: ["StandardLibraryExtensions"])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel System",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions", condition: .when(traits: ["System"])),
                .target(name: "Microsoft Windows 32 Kernel"),
                .product(name: "CPU", package: "cpu", condition: .when(traits: ["System"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["System"])),
                .product(name: "Random", package: "random", condition: .when(traits: ["System"])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Thread",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .product(name: "Error", package: "error", condition: .when(platforms: [.windows])),
                .product(name: "Memory", package: "memory", condition: .when(platforms: [.windows])),
                .product(name: "Cardinal", package: "cardinal", condition: .when(platforms: [.windows])),
                .target(name: "Microsoft Windows 32 Kernel Clock"),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Kernel Time",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .target(name: "Microsoft Windows 32 Kernel Clock"),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Identity",
            dependencies: [
                .target(name: "Microsoft Windows 32")
            ],
            linkerSettings: [
                .linkedLibrary("Advapi32", .when(platforms: [.windows]))
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Interop",
            dependencies: [
                .target(name: "Microsoft Windows 32")
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Loader",
            dependencies: [
                .target(name: "Microsoft Windows 32"),
                .product(name: "Loader", package: "loader", condition: .when(traits: ["Loader"])),
                .product(name: "Path", package: "path", condition: .when(traits: ["Loader"])),
                .product(name: "String", package: "string", condition: .when(traits: ["Loader"])),
            ]
        ),

        .target(
            name: "Microsoft Windows 32 Memory",
            dependencies: [
                .target(name: "Microsoft Windows 32"),
                .target(name: "Windows Memory Shims", condition: .when(platforms: [.windows])),
            ]
        ),

        .testTarget(
            name: "Microsoft Windows 32 Kernel Tests",
            dependencies: [
                .target(name: "Microsoft Windows 32 Kernel"),
                .target(name: "Microsoft Windows 32 Kernel Clock"),
                .target(name: "Microsoft Windows 32 Kernel Lock"),
                .target(name: "Microsoft Windows 32 Kernel Console"),
                .target(name: "Microsoft Windows 32 Kernel Directory"),
                .target(name: "Microsoft Windows 32 Kernel Environment"),
                .target(name: "Microsoft Windows 32 Kernel File"),
                .target(name: "Microsoft Windows 32 Kernel IO"),
                .target(name: "Microsoft Windows 32 Kernel Terminal"),
                .target(name: "Microsoft Windows 32 Kernel Memory Map"),
                .target(name: "Microsoft Windows 32 Kernel Process"),
                .target(name: "Microsoft Windows 32 Kernel Socket"),
                .target(name: "Microsoft Windows 32 Kernel System"),
                .target(name: "Microsoft Windows 32 Kernel Thread"),
                .target(name: "Microsoft Windows 32 Kernel Time"),
                .target(name: "Microsoft Windows 32"),
                .target(name: "Microsoft Windows 32 Memory"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["StandardLibraryExtensions"])),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Memory Allocation", package: "memory"),
                .product(name: "String", package: "string"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
                .product(name: "Clock", package: "clock"),
                .product(name: "Error", package: "error"),
                .product(name: "Path", package: "path"),
                .product(name: "Random", package: "random", condition: .when(platforms: [.windows])),
                .product(name: "CPU", package: "cpu", condition: .when(platforms: [.windows])),
                .product(name: "Memory", package: "memory"),
                .product(name: "IETF RFC 768", package: "ietf-rfc-768", condition: .when(platforms: [.windows], traits: ["IO", "StandardLibraryExtensions"])),
                .product(name: "Terminal", package: "terminal", condition: .when(traits: ["Terminal"])),
                .product(name: "Terminal Error", package: "terminal", condition: .when(traits: ["Terminal"])),
            ]
        ),
        .target(
            name: "Microsoft Windows 32 Message",
            dependencies: [
                .target(name: "Microsoft Windows 32"),
                .target(name: "Microsoft Windows 32 Kernel"),
                .target(name: "Microsoft Windows 32 Kernel Thread"),
                .product(name: "Error", package: "error", condition: .when(traits: ["Message"])),
            ],
            linkerSettings: [
                .linkedLibrary("User32", .when(platforms: [.windows]))
            ]
        ),

        .testTarget(
            name: "Microsoft Windows 32 Loader Tests",
            dependencies: [
                .target(name: "Microsoft Windows 32 Loader"),
                .product(name: "Loader", package: "loader", condition: .when(platforms: [.windows], traits: ["Loader"])),
            ]
        ),
        .testTarget(
            name: "Microsoft Windows 32 Message Tests",
            dependencies: [
                .target(name: "Microsoft Windows 32 Message")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
