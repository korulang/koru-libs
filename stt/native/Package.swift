// swift-tools-version: 6.0
// C-ABI shim over cohere-metal's Engine, producing libcohere.dylib for the
// koru `stt` package. Sibling-clone layout, same convention as koice's
// koru.json: cohere-metal lives next to koru-libs under ~/src.
import PackageDescription

let package = Package(
    name: "stt-cohere-shim",
    platforms: [.macOS("26.0")],
    products: [
        .library(name: "cohere", type: .dynamic, targets: ["CohereShim"]),
    ],
    dependencies: [
        .package(path: "../../../cohere-metal"),
    ],
    targets: [
        .target(name: "CohereShim", dependencies: [
            .product(name: "CohereMetal", package: "cohere-metal"),
        ]),
    ],
    swiftLanguageModes: [.v5]
)
