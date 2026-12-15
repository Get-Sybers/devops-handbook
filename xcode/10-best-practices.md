# Xcode best practices

The committed project model is the build system. Keep IDE state out and make every
shared scheme, build setting and package pin reproducible from the repository.

## Projects and workspaces

- One concern owns one target or package. The application project remains thin:
  application and test targets, schemes, signing and Apple-platform product resources.
- Use buildable folders for file membership where Xcode supports them. A source file
  does not require a manual edit to the project file.
- Commit `.xcworkspace` and `.xcodeproj` project files. Commit shared schemes under
  `xcshareddata/xcschemes/`.
- Never commit `xcuserdata/`, `.xcuserstate`, `DerivedData/`, or `.xcresult` bundles.

## Build settings

- Give each build setting one owning layer. Put project-wide policy in `.xcconfig`
  files and put target-specific values with the target.
- Pin Swift language mode, strict concurrency, warning policy, deployment targets,
  warnings-as-errors and test behaviour in the project model.
- Generate `Info.plist` from build settings. Edit entitlements and privacy manifests
  through Xcode's native editors.
- Declare every Run Script phase's input and output files. Enable user-script
  sandboxing.

## Dependencies

- Use Swift Package Manager and commit `Package.resolved`.
- Pin Xcode and pass `-disableAutomaticPackageResolution` for scripted builds.
- Run `xcodebuild -resolvePackageDependencies` only as an explicit dependency update.

## Build and test

- Use `xcodebuild build` and `xcodebuild test` for the gate.
- Run shared schemes for every supported destination.
- Use `.xctestplan` files for test organisation and `xcresulttool` for evidence.
- Treat previews as feedback; a test provides the gate evidence.
- Build with warnings as errors. Use `SWIFT_TREAT_WARNINGS_AS_ERRORS` and
  `GCC_TREAT_WARNINGS_AS_ERRORS`.

## Signing and release

- Configure signing identity and team in `.xcconfig` files.
- Keep certificates, private keys and notarisation credentials in the Keychain or CI
  secret store, never in source or build settings.
- Keep archive, signing and notarisation in `make full`, not `make conform`.
- Pin the Xcode version and export it as `DEVELOPER_DIR` for repeatable builds.
