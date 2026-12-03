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
            name: "Windows 32 Kernel",
            targets: ["Windows 32 Kernel"]
        ),
        .library(
            name: "Windows 32 Kernel Clock",
            targets: ["Windows 32 Kernel Clock"]
        ),
        .library(
            name: "Windows 32 Kernel Lock",
            targets: ["Windows 32 Kernel Lock"]
        ),
        .library(
            name: "Windows 32 Kernel Console",
            targets: ["Windows 32 Kernel Console"]
        ),
        .library(
            name: "Windows 32 Kernel Directory",
            targets: ["Windows 32 Kernel Directory"]
        ),
        .library(
            name: "Windows 32 Kernel Environment",
            targets: ["Windows 32 Kernel Environment"]
        ),
        .library(
            name: "Windows 32 Kernel File",
            targets: ["Windows 32 Kernel File"]
        ),
        .library(
            name: "Windows 32 Kernel IO",
            targets: ["Windows 32 Kernel IO"]
        ),
        .library(
            name: "Windows 32 Kernel Terminal",
            targets: ["Windows 32 Kernel Terminal"]
        ),
        .library(
            name: "Windows 32 Kernel Memory Map",
            targets: ["Windows 32 Kernel Memory Map"]
        ),
        .library(
            name: "Windows 32 Kernel Process",
            targets: ["Windows 32 Kernel Process"]
        ),
        .library(
            name: "Windows 32 Kernel Socket",
            targets: ["Windows 32 Kernel Socket"]
        ),
        .library(
            name: "Windows 32 Kernel System",
            targets: ["Windows 32 Kernel System"]
        ),
        .library(
            name: "Windows 32 Kernel Thread",
            targets: ["Windows 32 Kernel Thread"]
        ),
        .library(
            name: "Windows 32 Kernel Time",
            targets: ["Windows 32 Kernel Time"]
        ),

        .library(
            name: "Windows 32 Identity",
            targets: ["Windows 32 Identity"]
        ),
        .library(
            name: "Windows 32 Interop",
            targets: ["Windows 32 Interop"]
        ),
        .library(
            name: "Windows 32 Loader",
            targets: ["Windows 32 Loader"]
        ),
        .library(
            name: "Windows 32 Memory",
            targets: ["Windows 32 Memory"]
        ),

        .library(
            name: "Windows 32 Kernel Test Support",
            targets: ["Windows 32 Kernel Test Support"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/memory",
            branch: "main",
            traits: ["Lock", "Map", "Shared", "Cursor"]
        ),
        .package(
            url: "https://github.com/rule-codes/memory-allocation",
            branch: "main",
            traits: ["MemorySmall", "MemoryAllocatorArena", "MemoryInline"]
        ),
        .package(
            url: "https://github.com/rule-codes/clock",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/loader-vocabulary",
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
    ],
    targets: [

        .target(
            name: "Microsoft Windows 32",
            dependencies: []
        ),
        .target(
            name: "Windows Memory Shims",
            dependencies: []
        ),

        .target(
            name: "Windows 32 Kernel Core",
            dependencies: [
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
                    package: "memory-allocation"
                ),
                .product(name: "Clock", package: "clock"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Clock",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .product(name: "Clock", package: "clock"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Lock",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .target(name: "Windows 32 Kernel Clock"),
                .product(name: "Clock", package: "clock"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Console",
            dependencies: [
                .target(name: "Windows 32 Kernel Core")
            ]
        ),

        .target(
            name: "Windows 32 Kernel Directory",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .product(name: "Path", package: "path"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Environment",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Error", package: "error"),
                .product(name: "String", package: "string"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel File",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .product(name: "Path", package: "path"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Space", package: "space"),
                .product(name: "Pair", package: "pair"),
                .product(name: "String", package: "string"),
                .product(name: "Random", package: "random"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel IO",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "Windows 32 Kernel Core"),
                .product(name: "Byte", package: "byte"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Terminal",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .target(name: "Windows 32 Kernel IO"),
                .product(name: "Terminal", package: "terminal"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Memory Map",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocation",
                    package: "memory-allocation"
                ),
                .product(name: "Space", package: "space"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Process",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .target(name: "Windows 32 Kernel File"),
                .product(name: "Path", package: "path"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Socket",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "Windows 32 Kernel Core"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel System",
            dependencies: [
                .product(name: "Standard Library Extensions Span", package: "standard-library-extensions"),
                .target(name: "Windows 32 Kernel Core"),
                .product(name: "CPU", package: "cpu"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Random", package: "random"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Thread",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .product(name: "Error", package: "error"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Time",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .target(name: "Windows 32 Kernel Clock"),
            ]
        ),

        .target(
            name: "Windows 32 Kernel",
            dependencies: [
                .target(name: "Windows 32 Kernel Core"),
                .target(name: "Windows 32 Kernel Clock"),
                .target(name: "Windows 32 Kernel Lock"),
                .target(name: "Windows 32 Kernel Console"),
                .target(name: "Windows 32 Kernel Directory"),
                .target(name: "Windows 32 Kernel Environment"),
                .target(name: "Windows 32 Kernel File"),
                .target(name: "Windows 32 Kernel IO"),
                .target(name: "Windows 32 Kernel Terminal"),
                .target(name: "Windows 32 Kernel Memory Map"),
                .target(name: "Windows 32 Kernel Process"),
                .target(name: "Windows 32 Kernel Socket"),
                .target(name: "Windows 32 Kernel System"),
                .target(name: "Windows 32 Kernel Thread"),
                .target(name: "Windows 32 Kernel Time"),
            ]
        ),

        .target(
            name: "Windows 32 Identity",
            dependencies: [
                .target(name: "Microsoft Windows 32")
            ]
        ),

        .target(
            name: "Windows 32 Interop",
            dependencies: [
                .target(name: "Microsoft Windows 32")
            ]
        ),

        .target(
            name: "Windows 32 Loader",
            dependencies: [
                .target(name: "Microsoft Windows 32"),
                .product(name: "Loader Vocabulary", package: "loader-vocabulary"),
            ]
        ),

        .target(
            name: "Windows 32 Memory",
            dependencies: [
                .target(name: "Microsoft Windows 32"),
                .target(name: "Windows Memory Shims", condition: .when(platforms: [.windows])),
            ]
        ),

        .target(
            name: "Windows 32 Kernel Test Support",
            dependencies: [
                .target(name: "Windows 32 Kernel"),
                .target(name: "Windows 32 Loader"),
            ],
            path: "Tests/Support"
        ),

        .testTarget(
            name: "Windows 32 Kernel Tests",
            dependencies: [
                .target(name: "Windows 32 Kernel"),
                .target(name: "Windows 32 Kernel Test Support"),
                .target(name: "Windows 32 Kernel Memory Map"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
                .product(name: "Clock", package: "clock", condition: .when(platforms: [.windows])),
                .product(name: "Error", package: "error", condition: .when(platforms: [.windows])),
                .product(name: "Path", package: "path", condition: .when(platforms: [.windows])),
                .product(name: "Random", package: "random", condition: .when(platforms: [.windows])),
                .product(name: "CPU", package: "cpu", condition: .when(platforms: [.windows])),
                .product(name: "Memory", package: "memory", condition: .when(platforms: [.windows])),
            ]
        ),
        .testTarget(
            name: "Windows 32 Loader Tests",
            dependencies: [
                .target(name: "Windows 32 Loader"),
                .target(name: "Windows 32 Kernel Test Support"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
