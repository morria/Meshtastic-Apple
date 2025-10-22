# Building Meshtastic with Swift Package Manager

This project has been migrated to use Swift Package Manager (SPM) for better modularity and CLI build support.

## Project Structure

The codebase is now organized into four main modules:

### 📦 MeshtasticCore
Core business logic, models, helpers, and utilities:
- Models and data structures
- Extensions for Swift types
- Router and navigation logic
- Helpers (logging, location, MQTT, etc.)
- Enums and exports
- Resources (DeviceHardware.json)

### 📦 MeshtasticBLE
Bluetooth Low Energy management:
- BLEManager (main BLE controller)
- BluetoothManager (wrapper)
- PeripheralModel

### 📦 MeshtasticPersistence
Data persistence and Core Data:
- Persistence controller
- Core Data model and operations
- Query and update utilities

### 📦 MeshtasticUI
User interface components:
- SwiftUI views and layouts
- App Intents (Siri/Shortcuts integration)
- Tips framework integration
- UI resources and assets

## Building from Command Line

### Build all modules
```bash
swift build
```

### Build specific configuration
```bash
# Debug build (default)
swift build -c debug

# Release build
swift build -c release
```

### Run tests
```bash
swift test
```

### Clean build artifacts
```bash
swift package clean
```

## Building the iOS/macOS App

While the Swift modules can be built via CLI, the full iOS/macOS application (with widgets, entitlements, and resources) still requires Xcode:

```bash
# Build for iOS
xcodebuild -scheme Meshtastic -destination 'platform=iOS Simulator,name=iPhone 15'

# Build for macOS
xcodebuild -scheme Meshtastic -destination 'platform=macOS'
```

## Development Workflow

### Using Xcode
1. Open `Meshtastic.xcodeproj` or `Meshtastic.xcworkspace`
2. The project now references the SPM package structure
3. Build and run as normal (⌘R)

### Using CLI
1. Make changes to source files in `Sources/`
2. Build modules: `swift build`
3. Run tests: `swift test`
4. For full app testing, use Xcode

## Module Dependencies

```
MeshtasticUI
    ├── MeshtasticCore
    ├── MeshtasticBLE
    │   └── MeshtasticCore
    ├── MeshtasticPersistence
    │   └── MeshtasticCore
    └── MeshtasticProtobufs

External Dependencies:
- SQLite.swift (database)
- CocoaMQTT (MQTT client)
- SwiftProtobuf (protocol buffers)
```

## Advantages of SPM Structure

1. **Faster Builds**: Modules rebuild only when changed
2. **Better Modularity**: Clear separation of concerns
3. **CLI Support**: Build and test without opening Xcode
4. **Reusability**: Modules can be used independently
5. **Cleaner Dependencies**: Explicit module boundaries
6. **Better Testing**: Test modules in isolation

## Generating Protobufs

The project uses protocol buffers for Meshtastic communication. To regenerate:

```bash
./scripts/gen_protos.sh
```

This requires the `protoc` compiler to be installed.

## Troubleshooting

### "swift: command not found"
Ensure Swift is installed and in your PATH:
```bash
swift --version
```

On macOS, install Xcode Command Line Tools:
```bash
xcode-select --install
```

### Module not found
Clean and rebuild:
```bash
swift package clean
swift package resolve
swift build
```

### Xcode cache issues
```bash
rm -rf ~/Library/Developer/Xcode/DerivedData/
```

## CI/CD Integration

The SPM structure works seamlessly with CI systems:

```yaml
# Example GitHub Actions
- name: Build
  run: swift build -c release

- name: Test
  run: swift test
```

## Learn More

- [Swift Package Manager Documentation](https://swift.org/package-manager/)
- [Meshtastic Documentation](https://meshtastic.org)
- [Contributing Guide](CONTRIBUTING.md)
