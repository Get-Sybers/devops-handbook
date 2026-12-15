# UI Philosophy

## Core philosophy
The interface serves the person — every element earns its place by making the
task clearer, faster, or less error-prone; anything that does not is removed.

## How it manifests

- **Clarity over decoration.** A control communicates what it does before it
  communicates how it looks. Labels are precise. Icons carry a text
  equivalent. Colour is never the sole channel of meaning.
- **Consistency is trust.** The same action behaves the same way everywhere.
  Spacing, typography, and interaction patterns repeat predictably across
  screens. Deviation from an established pattern requires a reason the user
  would recognise.
- **Direct manipulation.** Where possible the person acts on the object
  itself — dragging, selecting, editing in place — rather than navigating to
  a separate form. The interface closes the gap between intent and effect.
- **Feedback is immediate.** Every action produces a visible response: a
  state change, a progress indicator, or a confirmation. Silence after an
  action is a defect.
- **Progressive disclosure.** Show what is needed now; reveal complexity as
  the person asks for it. Defaults are safe and sensible. Advanced controls
  exist but do not compete for attention with primary ones.
- **Accessibility is structural.** It is a property of the design, not a
  remediation layer. Semantic markup, keyboard navigation, sufficient
  contrast, and screen-reader support are built in from the first commit,
  not added before release.
- **Platform conventions first.** Use the platform's native controls,
  navigation patterns, and interaction idioms before inventing custom ones.
  A person who knows their platform should feel at home without a tutorial.

## Alignment with library design philosophies

**Stay native** reinforces platform conventions: use the operating system's
own controls (buttons, sheets, navigation stacks, tab bars) before building
custom widgets. A native control inherits accessibility, localisation, and
user familiarity for free. A custom control must earn all three from scratch.
