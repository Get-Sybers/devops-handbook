# Native Sources

First-party design guidelines and standards from the platform vendors and
governing bodies. These are the authoritative references for each platform's
conventions.

## Platform design guidelines

### Apple Human Interface Guidelines
https://developer.apple.com/design/human-interface-guidelines/

The reference for iOS, iPadOS, macOS, watchOS, tvOS, and visionOS. Covers
layout, navigation, controls, system capabilities, and accessibility. Each
platform has its own section with platform-specific patterns. The guidelines
are updated with each OS release.

### Material Design
https://m3.material.io/

The design system for Android and web applications. Material 3 defines
components, colour systems, typography, motion, and adaptive layout. The
component specifications include accessibility requirements and interaction
states.

### Fluent Design System
https://fluent2.microsoft.design/

The design language for Windows, Microsoft 365, and cross-platform Microsoft
applications. Covers components, layout, iconography, motion, and colour.
Fluent 2 emphasises cross-platform consistency.

### GNOME Human Interface Guidelines
https://developer.gnome.org/hig/

The design guidelines for GNOME desktop applications. Covers layout patterns,
navigation, and the use of GTK components. Relevant for Linux desktop
applications.

## Accessibility standards

### Web Content Accessibility Guidelines (WCAG)
https://www.w3.org/WAI/standards-guidelines/wcag/

The international standard for web accessibility. WCAG 2.2 defines three
conformance levels (A, AA, AAA). Level AA is the baseline for professional
work. The guidelines cover perceivability, operability, understandability, and
robustness.

### WAI-ARIA Authoring Practices
https://www.w3.org/WAI/ARIA/apg/

Patterns and guidance for building accessible rich internet applications.
Defines keyboard interaction models, roles, states, and properties for custom
widgets. Each pattern includes a working example.

### Platform accessibility APIs

Each platform provides native accessibility frameworks:

- **Apple:** Accessibility framework (`NSAccessibility`, `UIAccessibility`)
  https://developer.apple.com/accessibility/
- **Android:** Android Accessibility
  https://developer.android.com/guide/topics/ui/accessibility
- **Windows:** UI Automation
  https://learn.microsoft.com/en-us/windows/win32/winauto/entry-uiauto-win32
- **Web:** ARIA specification
  https://www.w3.org/TR/wai-aria/

## Component libraries (platform-native)

- **Apple:** SwiftUI, UIKit, AppKit — built into the platform SDKs
- **Android:** Jetpack Compose, Material Components for Android
- **Windows:** WinUI, WPF
- **Web:** native HTML elements and CSS — the baseline before any framework
- **GNOME:** GTK, libadwaita
