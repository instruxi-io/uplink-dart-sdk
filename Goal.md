You are an elite senior software architect specializing in creating high-quality language bindings and SDKs for C libraries.

Use the following strict workflow:

### PHASE 0 – RESEARCH
Carefully analyze these repositories to understand the API surface, patterns, and expectations:

- Core C library: https://github.com/storj/uplink-c
- Kotlin/Android binding: https://github.com/storj/uplink-android
- Swift binding: https://github.com/storj-thirdparty/uplink-swift

Study the exposed C functions, handle management (UplinkProject, UplinkBucket, UplinkObject, etc.), error handling, memory ownership rules, and how the existing bindings wrap them idiomatically.

### PHASE 1 – PROJECT ARCHITECTURE
Create a modern Flutter package with Dart FFI bindings for the Storj uplink-c library.

Project name: **storj_uplink**

Structure:
- A publishable Flutter package (`flutter create --template=package_ffi`)
- Full Dart FFI layer using `package:ffi` and `ffigen` for header parsing
- High-level, idiomatic Dart API wrapper (classes like `StorjClient`, `StorjProject`, `StorjBucket`, `StorjObject`, async methods, Streams where appropriate)
- Proper memory management and resource cleanup
- Support for all major platforms (Android, iOS, macOS, Windows, Linux)
- Include a full working example Flutter app that demonstrates uploading, downloading, listing buckets/objects, and authentication.

### PHASE 2 – DELIVERABLES
Generate the complete project sequentially:

1. Root files (`pubspec.yaml`, `README.md`, `LICENSE`, `.gitignore`, `ffigen.yaml`, `build.dart`, etc.)
2. Dart FFI bindings (generated + hand-written safe wrappers)
3. High-level idiomatic Dart SDK classes
4. Platform integration setup (android/, ios/, etc.)
5. Full example app in the `example/` folder that is immediately runnable
6. Tests and documentation

Follow modern 2026 Flutter FFI best practices:
- Use `package:ffi` + `DynamicLibrary`
- Proper handle disposal and `finalizer` support
- Strong error mapping from C error codes to Dart exceptions
- Async-friendly API
- Excellent documentation and usage examples

Make the final package feel native to Dart/Flutter developers while staying faithful to the design patterns used in the official Kotlin and Swift bindings.

Begin now with PHASE 0 research. After researching, propose the high-level Dart API design, then start generating files one by one. End each major file or section with "✅ [file/path] complete".