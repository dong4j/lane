# Repository Guidelines

## Project Structure

Lane is a native macOS menu bar app for SSH tunnel management. `Sources/Lane/` contains the SwiftUI and AppKit app, with views in `Views/`, tunnel management in `Engine/`, and MCP integration in `Agent/`. `Sources/LaneCore/` contains the OpenSSH models, parsers, and command builders. Tests live in `Tests/LaneCoreTests/`. Packaging and test helpers are in `scripts/`, design files are in `docs/design/`, and README images are in `docs/screenshots/`.

## Build and Development

Use macOS 14 or later and a Swift 6 toolchain. Install Python 3 for the loopback tests.

- `make build` packages a Debug app at `.build/Lane.app`.
- `make run` builds and opens the app. Quit the running instance first to load a fresh build.
- `swift test` runs the Swift package tests. Use `swift test --filter SettingsTests` for a focused run.
- `./scripts/test-loopback.py` runs the suite with temporary OpenSSH keys and local SSH and HTTP fixtures.

## Coding Style

Use four spaces for indentation, `UpperCamelCase` for types, and `lowerCamelCase` for methods and properties. Keep platform-independent SSH logic in `LaneCore`. Use `L10n.text` for app copy and supply both English and Simplified Chinese. Match nearby Swift style and run `git diff --check` before submitting.

## Testing

Use Swift Testing with `@Test` methods named for the behavior they verify, such as `roundTripsLanePreferences`. Run the loopback suite for changes to connection handling. For MCP changes, follow the [release verification guide](docs/09-release-verification.md) to exercise the packaged helper with the pinned SDK. Check affected UI in light and dark appearances.

## Commits and Pull Requests

Keep commits focused and use the history's `type(scope): summary` convention, such as `fix(ui): refine menu panel` or `docs: update the user guide`. In pull requests, describe the user-visible change, link the relevant issue if one exists, and list the checks you ran. Include screenshots for visual changes. Use sample hosts and addresses in fixtures, screenshots, and issue reports. Preserve attribution notices when editing reused code or design assets.
