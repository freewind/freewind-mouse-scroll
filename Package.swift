// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "freewind-mouse-scroll",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .executable(
            name: "freewind-mouse-scroll",
            targets: ["freewind_mouse_scroll"]
        ),
    ],
    targets: [
        .executableTarget(
            name: "freewind_mouse_scroll",
            path: "Sources"
        ),
    ]
)
