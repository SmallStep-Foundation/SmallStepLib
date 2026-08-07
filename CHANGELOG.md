# Changelog

All notable changes to SmallStep will be documented in this file.

## [Unreleased]

### Fixed
- **NSView+SSTag restored**: GNUstep gui (≤ 0.30) implements `-tag` and `-viewWithTag:` natively but **not** `-setTag:` on `NSView` (only `NSControl`/`NSCell` have it). The category was previously removed on the incorrect assumption that all three were native; it is back, supplying `-setTag:`/`-tag` via associated objects (compiled only on GNUstep, where AppKit's native methods would otherwise be overridden).

## [1.0.0] - 2026-01-26

### Added
- Initial release
- Platform detection (macOS, iOS, Linux)
- Cross-platform file system operations
- Platform-specific utilities for macOS, iOS, and Linux
- XDG Base Directory support for Linux
- Cocoa directory support for macOS/iOS

### Features
- `SSPlatform`: Platform detection and information
- `SSFileSystem`: Unified file system API
- `SSMacOSPlatform`: macOS-specific utilities
- `SSiOSPlatform`: iOS-specific utilities
- `SSLinuxPlatform`: Linux/GNUStep-specific utilities

### Documentation
- README with usage examples
- GNUmakefile for Linux/GNUStep builds
- CocoaPods podspec for iOS/macOS
