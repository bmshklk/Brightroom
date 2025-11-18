// swift-tools-version:5.9
import PackageDescription

let package = Package(
  name: "Brightroom",
  platforms: [
    .iOS(.v15)
  ],
  products: [
    .library(name: "BrightroomEngine", targets: ["BrightroomUI"]),
    .library(name: "BrightroomUI", targets: ["BrightroomUI"]),
    .library(name: "BrightroomUIPhotosCrop", targets: ["BrightroomUIPhotosCrop"])
  ],
  dependencies: [
    .package(url: "https://github.com/VergeGroup/Verge", from: "12.5.0"),
    .package(url: "https://github.com/FluidGroup/TransitionPatch", from: "1.0.3"),
    .package(url: "https://github.com/FluidGroup/PrecisionLevelSlider", from: "2.1.0"),
  ],
  targets: [
    .target(
      name: "BrightroomEngine",
      dependencies: ["Verge"]
    ),
    .target(
      name: "BrightroomUI",
      dependencies: ["BrightroomEngine", "Verge", "TransitionPatch"],
      swiftSettings: [
        // WORKAROUND: Disable optimization for Release builds to avoid Xcode 26 compiler crash
        // Swift 6.2.1 CopyPropagation pass bug: "Found a leaked owned value that was never consumed"
        // Error occurs with IfChangedBox<T> (~Copyable) in nested closures with [weak self] capture
        // Affects multiple files: CropView.swift:404-424, BlurryMaskingView.swift:183-210, and others
        // This is a cascading compiler bug - fixing one location reveals another
        // Only solution: disable optimization for entire BrightroomUI target until Apple/Verge fixes it
        .unsafeFlags(["-Onone"], .when(configuration: .release))
      ]
    ),
    .target(
      name: "BrightroomUIPhotosCrop",
      dependencies: ["BrightroomUI", "PrecisionLevelSlider"]
    )
  ]
)
