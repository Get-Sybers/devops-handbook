# Maintainability

Keeping a UI maintainable means keeping it consistent, accessible, and aligned
with its platform — not just today, but as the product and the platform evolve.

## Design system adherence

A design system is the single source of truth for spacing, typography, colour,
and component behaviour. Every screen draws from it; no screen invents its own
values. When a new pattern is needed, it is added to the system first and then
used — never the reverse. Hardcoded values (magic numbers for padding, inline
hex colours, one-off font sizes) are defects. They drift from the system
silently and compound over time.

Review the system itself on a regular cadence. Unused tokens and components
accumulate; removing them keeps the system honest. A token that nothing
references is dead weight, not future-proofing.

## Accessibility regression

Accessibility is structural (see 02-topic-philosophy.md), which means regression
is a structural failure. Guard against it:

- **Automated checks run in CI.** Contrast ratios, missing labels, heading
  order, focus traps — these are machine-verifiable and belong in the gate.
- **Keyboard navigation is tested with every new flow.** A flow that works
  only with a pointer is incomplete.
- **Screen-reader announcements are part of the test plan.** A control that
  is visually clear but silent to VoiceOver or TalkBack is inaccessible.
- **Dynamic type and reduced motion are tested.** The interface respects the
  person's system settings, not just the designer's preferred viewport.

## Platform-native component drift

Platform vendors update their design guidelines (Apple HIG, Material Design,
Fluent) with each major OS release. Native controls pick up these changes
automatically; custom controls do not. This is the cost of a custom widget:
every platform update is a maintenance event.

Maintain a register of custom components and the native control each one
replaces. On each major platform release, review whether the native control
now covers the custom one's purpose. If it does, migrate back — a custom
control that duplicates a native one is debt, not differentiation.

## Consistent spacing, typography, and colour

Consistency is trust (see 02-topic-philosophy.md). It erodes when contributors
reach for approximate values instead of system tokens.

- **Spacing** uses a fixed scale (4pt, 8pt, 12pt, 16pt, 24pt, 32pt, or
  whatever the system defines). No value outside the scale.
- **Typography** uses named styles (title, headline, body, caption), not raw
  font sizes. A new style is a system-level decision, not a per-screen one.
- **Colour** uses semantic tokens (primary, surface, error, on-surface), not
  raw values. A colour communicates meaning; a hex code communicates nothing.

## Interaction pattern consistency

As features grow, new screens introduce new interactions. Without discipline,
the interface becomes a museum of every idea anyone ever had. Guard against
this:

- **Same action, same gesture, everywhere.** Delete is always destructive-red
  and asks for confirmation. Save is always in the same position. Navigation
  follows the same hierarchy. An inconsistency that "makes sense in context"
  still breaks the person's muscle memory.
- **Document patterns before building.** A pattern registered in the design
  system is discoverable and reusable. A pattern invented inside a feature
  branch is neither.
- **Audit new screens against existing ones.** Before shipping a new flow,
  compare it side-by-side with the nearest existing flow. Differences that
  are not justified by a difference in purpose are bugs.

## Testing visual regressions

Code tests verify behaviour; visual regression tests verify appearance.
Both are needed.

- **Snapshot tests** capture the rendered output of a component at a known
  state. A diff against the golden file surfaces unintended changes to
  layout, spacing, colour, and typography.
- **Golden files are committed.** They are the visual spec, the same way a
  test fixture is the behavioural spec. A change to a golden file is a
  reviewed change to the interface.
- **Test across states.** A button has idle, hover, pressed, focused, and
  disabled states. A snapshot of only the idle state misses five regressions.
- **Test at platform-defined breakpoints.** A responsive layout that works at
  one viewport and breaks at another is a regression the person will find
  before the test suite does.
