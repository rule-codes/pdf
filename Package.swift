// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "pdf",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "PDF", targets: ["PDF"]),
        .library(name: "PDF Test Support", targets: ["PDF Test Support"]),
    ],
    traits: [
        .trait(name: "HTML", description: "Author documents with HTML views and CSS"),
        .trait(name: "Markdown", description: "Author documents with Markdown", enabledTraits: ["HTML"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/html",
            branch: "main",
            traits: [.trait(name: "Markdown", condition: .when(traits: ["Markdown"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/pdf-html-render",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(url: "https://github.com/rule-codes/pdf-render", branch: "main"),
    ],
    targets: [
        .target(
            name: "PDF",
            dependencies: [
                // Unconditional until SwiftPM resolves mixed trait requests
                // (rule-codes/toolchain-issues#1); the code stays behind #if HTML.
                .product(name: "HTML", package: "html"),
                .product(name: "PDF HTML Rendering", package: "pdf-html-render"),
                .product(name: "File System", package: "file-system"),
                .product(name: "Kernel", package: "kernel"),
                .product(name: "PDF Rendering", package: "pdf-render"),
            ]
        ),
        .target(
            name: "PDF Test Support",
            dependencies: [
                .target(name: "PDF")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "PDF Tests",
            dependencies: [
                .product(name: "Byte", package: "byte"),
                .target(name: "PDF"),
                .product(name: "HTML", package: "html"),
                .target(name: "PDF Test Support"),
            ],
            path: "Tests/PDF Tests"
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
