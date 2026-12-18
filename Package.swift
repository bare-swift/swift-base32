// swift-tools-version: 6.4
// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Copyright (c) 2026 The bare-swift Project Authors.

import PackageDescription

let package = Package(
    name: "swift-base32",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "Base32", targets: ["Base32"])
    ],
    dependencies: [
        .package(url: "https://github.com/swiftlang/swift-docc-plugin.git", from: "1.4.0")
    ],
    targets: [
        .target(name: "Base32"),
        .testTarget(
            name: "Base32Tests",
            dependencies: ["Base32"]
        )
    ]
)
