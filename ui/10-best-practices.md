# UI Best Practices

## 1. Clarity over decoration

A control communicates its purpose before its appearance. Labels are precise
and describe the outcome of the action ("Save document", not "Submit"). Icons
carry a text equivalent. Colour reinforces meaning but is never the sole
channel — a colour-blind user reads the same interface without loss.

Remove before adding. If an element can be taken away without making the task
harder, it does not belong. White space is a design tool, not wasted screen.

## 2. Consistency

The same action behaves the same way everywhere in the application. Button
placement, gesture behaviour, navigation patterns, and terminology repeat
across screens. Deviation from an established pattern requires a reason the
person using the interface would recognise — not a reason the designer finds
interesting.

Spacing, typography, and colour follow a scale. A design token system (or the
platform's built-in one) enforces this mechanically.

## 3. Accessibility as foundation

Accessibility is a property of the design, not a remediation pass before
release.

- **Semantic markup** is the starting point. A button is a button element, not
  a styled div. A heading is a heading at the correct level.
- **Keyboard navigation** covers every interactive element. Focus order follows
  the visual layout. Focus indicators are visible.
- **Contrast** meets WCAG AA at minimum (4.5:1 for body text, 3:1 for large
  text and UI components).
- **Screen-reader support** is tested with the platform's native reader
  (VoiceOver, TalkBack, Narrator, Orca) — not assumed from markup alone.
- **Motion** respects the reduced-motion preference. Animation that conveys
  meaning has a non-animated fallback.

## 4. Platform-native conventions

Use the platform's own controls, navigation patterns, and interaction idioms
before building custom ones. A native date picker inherits accessibility,
localisation, and user familiarity for free. A custom widget must earn all
three from scratch.

This applies to:
- **Navigation:** tab bars, navigation stacks, sidebars, and drawers as the
  platform defines them.
- **Controls:** buttons, toggles, sliders, pickers, and text fields from the
  platform's component library.
- **Gestures:** swipe, long-press, pinch, and drag as the platform's users
  expect them.
- **System integration:** share sheets, notifications, clipboard, and
  drag-and-drop through the platform's APIs.

A custom control is justified only when the platform provides no native
equivalent for the interaction required.

## 5. Responsive design

The interface adapts to the available space — it does not assume a fixed
viewport. This means:

- **Layouts reflow** from single-column on narrow screens to multi-column on
  wide ones. Content priority determines what appears first.
- **Touch targets** are at least 44×44 points on touch devices. Spacing
  between interactive elements prevents accidental taps.
- **Text scales** with the user's preferred size setting. No fixed font sizes
  that override system preferences.
- **Images and media** scale proportionally and do not overflow their
  containers.

## 6. Progressive disclosure

Show what is needed now. Reveal complexity as the person asks for it.

- **Defaults are safe and sensible.** A new user reaches a working state
  without configuring anything.
- **Advanced controls exist** but do not compete for attention with primary
  ones. They are reachable, not prominent.
- **Empty states** guide the person toward their first action rather than
  displaying a blank screen.
- **Error messages** state what went wrong, what the person can do about it,
  and nothing else.

## 7. Feedback

Every action produces a visible response. Silence after an action is a defect.

- **State changes** are immediate and visible — a toggled setting reflects
  its new state, a submitted form confirms receipt.
- **Progress indicators** appear for any operation that takes more than a
  moment. Determinate indicators (a progress bar) are preferred over
  indeterminate ones (a spinner) when the duration is predictable.
- **Destructive actions** require confirmation. The confirmation names what
  will be lost, not just "Are you sure?"
- **Success and failure** are communicated through the interface, not
  swallowed silently. A failed save is worse than an error message.

## 8. Typography

- Use the platform's system font unless the brand requires a specific
  typeface. System fonts render at native quality and respect the user's
  accessibility settings.
- Establish a type scale with no more than four or five sizes. Each size has a
  defined role (heading, subheading, body, caption, label).
- Line length stays between 45 and 75 characters for body text. Longer lines
  are harder to track; shorter lines break too often.
- Line height is 1.4–1.6 for body text. Headings are tighter (1.1–1.3).

## 9. Colour

- Build from the platform's semantic colours (label, background, separator,
  accent) before defining custom values. Semantic colours adapt to light mode,
  dark mode, and high-contrast settings automatically.
- Define a palette of no more than five or six intentional colours. Each has a
  role: primary action, secondary action, success, warning, error, neutral.
- Never use colour as the sole indicator of state. Pair it with an icon, label,
  or shape change.
- Support dark mode from the start. A dark mode that is bolted on after
  development looks bolted on.

## 10. Interaction patterns

- **Tap/click targets** are large enough to hit without precision. Group
  related actions; separate destructive ones from constructive ones.
- **Undo over confirmation.** Where possible, let the person reverse an action
  rather than confirming it in advance. "Message sent — Undo" is faster than
  "Are you sure you want to send?"
- **Loading states** are not blank. A skeleton screen or placeholder content
  communicates structure before data arrives.
- **Animations** serve function (orienting the person during a transition) and
  are short (200–300ms). Decorative animation is removed.
- **Drag and drop** follows platform conventions for initiation, visual
  feedback during the drag, and drop-target indication.
