---
version: alpha
name: HouseMira
description: Warm sand family-management app. Light-first Material 3 shell, Outfit headings over Figtree body.
colors:
  primary: "#8A7254"
  primary-strong: "#7A6348"
  on-primary: "#FFFFFF"
  secondary: "#7A6348"
  tertiary: "#634F39"
  neutral: "#FAF8F5"
  surface: "#FFFFFF"
  surface-muted: "#F0EBE3"
  border: "#E4DACE"
  muted: "#C9B99A"
  muted-strong: "#B8A080"
  success: "#2E7D32"
  warning: "#F57C00"
  info: "#1976D2"
  error: "#BA1A1A"
  type:
    chores-50: "#FFF8E1"
    chores-100: "#FFF3D0"
    chores-400: "#FFB300"
    chores-500: "#F57F17"
    chores-600: "#E65100"
    appointment-50: "#E3F2FD"
    appointment-100: "#BBDEFB"
    appointment-400: "#42A5F5"
    appointment-500: "#2196F3"
    appointment-600: "#1E88E5"
    birthday-50: "#FCE4EC"
    birthday-100: "#F8BBD0"
    birthday-400: "#EC407A"
    birthday-500: "#E91E63"
    birthday-600: "#D81B60"
    renewal-50: "#E0F2F1"
    renewal-100: "#B2DFDB"
    renewal-400: "#26A69A"
    renewal-500: "#009688"
    renewal-600: "#00897B"
    vaccine-50: "#EDE7F6"
    vaccine-100: "#D1C4E9"
    vaccine-400: "#7E57C2"
    vaccine-500: "#673AB7"
    vaccine-600: "#5E35B1"
    reimbursement-50: "#E8F5E9"
    reimbursement-100: "#C8E6C9"
    reimbursement-400: "#66BB6A"
    reimbursement-500: "#4CAF50"
    reimbursement-600: "#388E3C"
    custom-50: "#F5F5F5"
    custom-100: "#EEEEEE"
    custom-400: "#9E9E9E"
    custom-500: "#757575"
    custom-600: "#616161"
  note:
    yellow-bg: "#FFFBEB"
    yellow-tile: "#FEF3C7"
    yellow-icon: "#D97706"
    pink-bg: "#FFF1F2"
    pink-tile: "#FFE4E6"
    pink-icon: "#E11D48"
    blue-bg: "#EFF6FF"
    blue-tile: "#DBEAFE"
    blue-icon: "#2563EB"
    green-bg: "#F0FDF4"
    green-tile: "#DCFCE7"
    green-icon: "#16A34A"
    orange-bg: "#FFF7ED"
    orange-tile: "#FFEDD5"
    orange-icon: "#EA580C"
typography:
  display-large:
    fontFamily: Figtree
    fontSize: 57px
    fontWeight: 400
    lineHeight: 1.12
    letterSpacing: -0.25px
  display-medium:
    fontFamily: Figtree
    fontSize: 45px
    fontWeight: 400
    lineHeight: 1.16
  display-small:
    fontFamily: Figtree
    fontSize: 36px
    fontWeight: 400
    lineHeight: 1.22
  headline-large:
    fontFamily: Figtree
    fontSize: 32px
    fontWeight: 400
    lineHeight: 1.25
  headline-medium:
    fontFamily: Figtree
    fontSize: 28px
    fontWeight: 400
    lineHeight: 1.29
  headline-small:
    fontFamily: Figtree
    fontSize: 24px
    fontWeight: 400
    lineHeight: 1.33
  title-large:
    fontFamily: Figtree
    fontSize: 22px
    fontWeight: 400
    lineHeight: 1.27
  title-medium:
    fontFamily: Figtree
    fontSize: 16px
    fontWeight: 500
    lineHeight: 1.5
    letterSpacing: 0.15px
  title-small:
    fontFamily: Figtree
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.43
    letterSpacing: 0.1px
  body-large:
    fontFamily: Figtree
    fontSize: 16px
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: 0.15px
  body-medium:
    fontFamily: Figtree
    fontSize: 14px
    fontWeight: 400
    lineHeight: 1.43
    letterSpacing: 0.25px
  body-small:
    fontFamily: Figtree
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.33
    letterSpacing: 0.4px
  label-large:
    fontFamily: Figtree
    fontSize: 14px
    fontWeight: 500
    lineHeight: 1.43
    letterSpacing: 0.1px
  label-medium:
    fontFamily: Figtree
    fontSize: 12px
    fontWeight: 500
    lineHeight: 1.33
    letterSpacing: 0.5px
  label-small:
    fontFamily: Figtree
    fontSize: 11px
    fontWeight: 600
    lineHeight: 1.45
  screen-title:
    fontFamily: Outfit
    fontSize: 27px
    fontWeight: 700
    lineHeight: 1.2
  section-title:
    fontFamily: Outfit
    fontSize: 20px
    fontWeight: 700
    lineHeight: 1.25
  nav-label:
    fontFamily: Figtree
    fontSize: 10px
    fontWeight: 500
    lineHeight: 1.2
rounded:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  sheet: 20px
  xl: 24px
  pill: 28px
  art: 40px
  full: 9999px
spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  xxl: 48px
motion:
  fast:
    duration: 150ms
    timingFunction: ease-out
  normal:
    duration: 300ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  slow:
    duration: 500ms
    timingFunction: ease-in-out
---

## Overview

HouseMira is a family management app: reminders, notes, people and account, in
English and Portuguese. The visual identity is **warm sand**: a limestone page,
white cards, and one muted clay accent. Nothing in the interface is pure grey —
every neutral carries a little warmth, which is what makes a utility app for
families feel domestic rather than clinical.

Color beyond the sand ramp is functional, not decorative: reminder types, family
roles and illustration accents each get one fixed hue ramp, and state gets the
status colors. Those ramps exist so a new screen reuses a step instead of
inventing a shade.

The layout language comes from fixed-width mobile artboards (430px reference)
with generous rounding: cards at 16–20px, sheets at 24px, primary actions as
28px pills. Depth is a soft warm shadow, never a hard border-heavy box.

**Light-first by design.** Every screen paints `SandPalette.sand50` as its
background, so the app runs in light mode only. The Material 3 dark scheme still
exists in code but is intentionally not wired into `MaterialApp`. Do not build
half-dark screens.

Two facts decide almost every new screen:

1. If it is a surface, it is white on sand — not sand on sand, not grey on grey.
2. If it is a title, it is Outfit; everything else is Figtree.

The palette is implemented once in [sand_palette.dart](@packages/house_mira_core/lib/theme/sand_palette.dart);
the measured scale in [app_constants.dart](@packages/house_mira_core/lib/theme/app_constants.dart).
This file mirrors them. If the two disagree, the Dart code is right and this
file is a bug.

## Colors

Three layers, in this order of authority: **sand** (brand, surfaces,
interaction), **status** (state), and **hue ramps** (reminder types, family
roles, illustration accents). Every color except the note tints is declared
once in [sand_palette.dart](@packages/house_mira_core/lib/theme/sand_palette.dart);
this file mirrors it. Outside those two palette files, no file in `lib/` or a
package `lib/` may spell a color out — `tool/check_design_tokens.py` fails the
build if one does.

### Brand sand

One ramp carries the interface. `sand500` is the only interactive brand color:
it fills primary buttons, the active navigation item, and focus rings.

| Token | Hex | Use |
| --- | --- | --- |
| `sand50` — neutral | `#FAF8F5` | The page. Every screen root. |
| `sand100` — surface muted | `#F0EBE3` | Inset blocks, unselected chrome, subtle fills. |
| `sand200` — border | `#E4DACE` | 1px outlines on cards, fields and headers. |
| `sand300` — muted | `#C9B99A` | Placeholders, disabled fills, hairlines. |
| `sand400` — muted strong | `#B8A080` | Secondary body text, icons at rest. |
| `sand500` — primary | `#8A7254` | Primary actions, selected navigation, brand mark. Never body text. |
| `sand600` — primary strong | `#7A6348` | Primary-colored *text*, pressed states, secondary icons. |
| `sand700` — tertiary | `#634F39` | The darkest text: screen titles, headings, emphasized numerals. |
| `surface` | `#FFFFFF` | Cards, list tiles, input fields, illustration tiles. |
| `scrim` | `#000000` | Modal barrier and image scrim only. Never a surface fill. |

**Warm shadows.** Depth is `sand600` at three opacities, exposed as
`SandPalette.shadowSoft` (6%, `#0F7A6348`), `shadowMedium` (15%, `#267A6348`)
and `shadowStrong` (30%, `#4D7A6348`). Use those three; never a neutral black
shadow.

**Unwired dark tokens.** `SandPalette.night500–950` (`#3A322B` to `#120E0C`)
exist so a future dark scheme cannot start from grey. Light mode never reads
them, and neither should new code until dark mode is designed and wired.

**Contrast contract.** White on `sand500` measures 4.55:1 — AA for normal text,
so the 16px bold label and the FAB pass. `sand500` itself is never body text:
primary-colored *text* uses `sand600` (5.35:1 on `sand50`) or `sand700`
(7.32:1). `sand300` on `sand50` is 1.82:1 and white on `sand300` is 1.93:1;
both are reserved for disabled fills and hairlines, which WCAG 1.4.3 exempts.

### Reminder type colors

Reminders are color-coded by type, and the same five-step ramp (`50`, `100`,
`400`, `500`, `600`) is used everywhere the type appears — filter chip, card
icon tile, date chip:

| Type | Ramp | 50 | 500 | 600 |
| --- | --- | --- | --- | --- |
| Chores | amber | `#FFF8E1` | `#F57F17` | `#E65100` |
| Appointment | blue | `#E3F2FD` | `#2196F3` | `#1E88E5` |
| Birthday | rose | `#FCE4EC` | `#E91E63` | `#D81B60` |
| Renewal | teal | `#E0F2F1` | `#009688` | `#00897B` |
| Vaccine | purple | `#EDE7F6` | `#673AB7` | `#5E35B1` |
| Reimbursement | green | `#E8F5E9` | `#4CAF50` | `#388E3C` |
| Custom | grey | `#F5F5F5` | `#757575` | `#616161` |

Usage rule: `50` fills an unselected chip or a card tile, `100` is its border,
`600` is unselected text, `500` fills the selected chip, `400` colors an icon
on a 16%-opacity tint of the same hue.

### Note tints

Notes are tinted, not colored: the tint is always a 50-level wash with a white
or tile-level icon square, so the note still reads as paper.

| Tint | Card background | Icon tile | Icon |
| --- | --- | --- | --- |
| Yellow | `#FFFBEB` | `#FEF3C7` | `#D97706` |
| Pink | `#FFF1F2` | `#FFE4E6` | `#E11D48` |
| Blue | `#EFF6FF` | `#DBEAFE` | `#2563EB` |
| Green | `#F0FDF4` | `#DCFCE7` | `#16A34A` |
| Orange | `#FFF7ED` | `#FFEDD5` | `#EA580C` |

Implemented in [note_color_palette.dart](@packages/house_mira_notes/lib/presentation/utils/note_color_palette.dart).
Note tints are the one palette that lives outside `sand_palette.dart`, because
the note feature owns the allowlist of tint names.

### Status colors

State only — a banner, badge, validation message or destructive affordance.
They never become a page or card background beyond the soft wash.

| Token | Hex | Use |
| --- | --- | --- |
| `success` | `#2E7D32` | Positive confirmation text and icons. |
| `successSoft` | `#D9F5EA` | Success banner wash. |
| `successInk` | `#27835F` | Success text on `successSoft`. |
| `warning` | `#F57C00` | Warnings that are not errors. |
| `info` | `#1976D2` | Neutral informational callouts. |
| `error` | `#BA1A1A` | Errors and destructive menu items. |
| `errorSoft` | `#FDF2F2` | Error banner background. |
| `errorBorder` | `#FAD1D1` | Error banner hairline. |
| `errorContainer` | `#FFDAD6` | Material error container (scheme only). |
| `onErrorContainer` | `#93000A` | Text on `errorContainer`. |
| `errorDark` | `#FFB4AB` | Dark-scheme error; unused while light-only. |

### Role colors

Family role chips, permission tiles and avatars. Each role has one
`background`/`ink` pair for the chip and one muted `avatar` ring. These are the
only four role palettes; a new role reuses one instead of adding a hue.

| Role | Background | Ink | Avatar |
| --- | --- | --- | --- |
| Admin | `#F6D584` | `#9B6500` | `#70969A` |
| Parent | `#D9E8FF` | `#3974C9` | `#3D76A8` |
| Child | `#E8DFFF` | `#6D4BD2` | `#B47D88` |
| Member | `#D9F5EA` | `#27835F` | `#8A7592` |

### Accent colors

Tinted illustration cards, banners and prompts. Each hue is a five-step ramp so
one surface, its hairline, its icon and its text are always the same family:

| Hue | Soft (surface) | Tile | Border | Icon | Ink (text) |
| --- | --- | --- | --- | --- | --- |
| Amber | `#FFFBEB` | `#FEF3C7` | `#FDE68A` | `#D97706` | `#B45309` |
| Blue | `#EFF6FF` | `#DBEAFE` | `#BFDBFE` | `#3B82F6` | `#1D4ED8` |
| Rose | `#FFF1F2` | `#FFE4E6` | `#FECDD3` | `#FB7185` | `#E11D48` |
| Green | `#F0FDF4` | `#DCFCE7` | — | `#16A34A` | — |
| Orange | `#FFF7ED` | `#FFEDD5` | — | `#EA580C` | — |

Green and orange ship the three steps their screens need (soft, tile, icon);
a new green or orange surface adds the missing border/ink steps to
`AccentColors` first rather than reaching for a neighbouring shade.

## Typography

Two bundled families, no runtime fetching, no other families:

- **Figtree** is the app font. Body, labels, navigation, numbers, everything
  that is not a heading.
- **Outfit** is the display font. Screen titles, section titles, empty-state
  headlines, and the wordmark. It is geometric and slightly heavier; it carries
  the brand.

Rules:

- Body copy stays at 12px or above. `label-small` (11px) and `nav-label`
  (10px) are the only smaller steps: badges, annotations and bottom-navigation
  labels, never wrapped prose.
- Screen titles are `screen-title` (Outfit 27/700) on full screens and
  `section-title` (Outfit 20/700) inside cards and sheets. Header titles use
  `section-title` at `tertiary`.
- Numerals inside cards (amounts, counts, days) use `title-medium` at weight
  700 rather than a display size.
- Line height is generous (≥1.33) for anything that wraps; never set a
  multi-line body style below 1.4.

The `TextTheme` in [app_theme.dart](@packages/house_mira_core/lib/theme/app_theme.dart)
supplies the Figtree ramp. Outfit is applied per widget with
`AppConstants.fontFamilyDisplay`, so it stays visible in the code where it
matters. Never write a family name as a string: the guard rejects it.

The scale is closed: `10, 11, 12, 14, 16, 20, 22, 24, 27, 28, 32, 36, 45, 57`.
A size outside that list is a bug — snap it to the nearest step instead of
adding a token.

## Layout

Mobile-first, one column, 430dp reference width. Content is never edge-to-edge:
horizontal page padding is 20–24px, and card interiors are 16px (14px vertical
on dense reminder tiles).

- **Screen skeleton:** `Scaffold` → `SandHeader` (or a brand header) → scrollable
  body → optional bottom navigation. Screen background is always `sand50`.
- **Body rhythm:** sections are separated by `lg` (24px). Inside a section,
  items are separated by `md` (16px). Between a label and its field, `sm` (8px).
- **The 2px ladder:** every gap, padding, inset and offset is an **even** number
  of logical pixels. `4 / 8 / 16 / 24 / 32 / 48` are the preferred rungs;
  intermediate even values (`6, 10, 12, 14, 18, 20, 22, 26, 28, 40, 56, 64`)
  are legal. `1px` is the only allowed odd value and only for hairlines,
  dividers and optical nudges. An odd layout value is a bug —
  `tool/check_design_tokens.py` rejects it.
- **Tap targets:** minimum 40x40 with a 44x44 hit area. Primary CTAs are 56px
  tall (60px when they carry a trailing icon and need to absorb long Portuguese
  labels).
- **Max content width:** 500px for text blocks inside a card; 290px for
  centered empty-state copy. Beyond that, text becomes hard to scan on phone.

Breakpoints exist for tablets and desktop (600 / 900 / 1200) but the shipped UI
is phone-only. New work should not invent a tablet layout without a design.

## Elevation & Depth

Depth is **warm shadow plus a hairline**, never a hard drop shadow. A surface
earns elevation by being white on sand; the shadow only softens the edge.

| Level | Use | Recipe |
| --- | --- | --- |
| 0 | Body, headers, navigation bar | none; separated by a `sand200` hairline |
| 1 | Cards, list tiles, inputs | `SandPalette.shadowSoft`, or no shadow plus 1px `sand200` |
| 2 | Primary CTA, floating action button | `SandPalette.shadowMedium` |
| 3 | Illustration tiles, modal sheets | `SandPalette.shadowStrong` |

All three shadows are `sand600` at 6%, 15% and 30% opacity, so the shadow is
always warm — a neutral black shadow on sand reads dirty. `scrim` (pure black)
is the only other dark overlay and belongs to modal barriers and image scrims,
never to a resting surface. Material 3 elevation values (0/1/3/6/8/12) remain
available for framework widgets; do not mix the two systems on one surface.

Two decorative glows are the only non-sand shadows: illustration tiles pair a
same-hue glow at 18% (the notes empty-state artwork), and role avatar tiles use
their role ink at 25% as a halo. Neither is a resting surface shadow, so do not
copy them onto a card.

## Shapes

Rounding is the most recognizable part of the identity: everything is rounded,
and rounder than Material defaults.

- `lg` (16px) — inputs, list tiles, small cards, icon buttons, secondary
  buttons, Material button/input theme.
- `sheet` (20px) — member cards, dense tiles.
- `xl` (24px) — reminder and note cards, sheets, dialogs, hero surfaces.
- `pill` (28px) — primary CTAs and action pills. `full` (9999px) for chips,
  avatars and badges.
- `md` (12px) — small nested chips inside a card. Never the outer shape of a
  card.
- `sm` (8px) — soft nested marks; `xs` (4px) — checkboxes and inner marks only.
- `art` (40px) — empty-state illustration tiles and artwork only.

The scale is closed: `4, 8, 12, 16, 20, 24, 28, 40, 9999`. Snap a hand-written
radius to the nearest step; `tool/check_design_tokens.py` rejects a numeric
`BorderRadius.circular(N)`. Never square a corner on a card, sheet or button.
Nested radii should be smaller than their parent (a 12px chip inside a 20px
card), so the nesting reads.

## Motion & Micro-interaction

Motion is short and quiet; it confirms a tap, it does not perform.

- **fast (150ms, ease-out):** state changes, button fill, chip selection,
  navigation item press (`scale(0.94)`).
- **normal (300ms, cubic-bezier(0.2, 0, 0, 1)):** page and tab transitions,
  sheet entry, list item insertion.
- **slow (500ms, ease-in-out):** ambient loops only — the pulsing FAB glow,
  the floating hero illustration.

Rules: animate opacity, transform and color, never layout size. Never loop an
animation except an ambient accent, and stop ambient loops under
`E2E_MODE` so device tests stay deterministic. Buttons must show a pressed
state even when the theme handles it, because most custom controls in this app
are hand-built.

## Voice & Content Strategy

Warm, plain, and specific. The app talks like a family member who is organized:
short sentences, no product jargon, no exclamation marks.

- **Second person, present tense:** "Shared thoughts, grocery lists, or
  important family info will appear here."
- **Empty states explain rather than apologize.** Title states the situation
  ("No notes yet"), body says what will fill it, CTA gives the next step
  ("Create Your First Note"). Never "Oops!".
- **Errors state the action and the fix**, in one line: "Couldn't create the
  reminder. Check your connection and try again." Never expose a raw exception.
- **Buttons are verbs in title case:** "Save Changes", "Invite Members",
  "Create Your First Note".
- **Labels are short nouns**, sentence case: "Family name", "Due date".
- **Portuguese is a first-class locale, not a translation pass.** PT strings are
  often longer; never assume a fixed-width button (see the `FittedBox` guard on
  the notes empty CTA).
- All user-visible copy lives in `packages/house_mira_core/lib/l10n/app_en.arb`
  and `app_pt.arb`. A hardcoded string is a bug.

## Components

```yaml
components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    typography: "{typography.title-medium}"
    rounded: "{rounded.pill}"
    padding: 18px 24px
  button-primary-hover:
    backgroundColor: "{colors.primary-strong}"
    textColor: "{colors.on-primary}"
  button-primary-disabled:
    backgroundColor: "{colors.muted}"
    textColor: "{colors.on-primary}"
  button-secondary:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.primary-strong}"
    rounded: "{rounded.lg}"
    padding: 16px 24px
  button-ghost:
    backgroundColor: "{colors.surface-muted}"
    textColor: "{colors.secondary}"
    rounded: "{rounded.full}"
    height: 40px
  text-field:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.secondary}"
    rounded: "{rounded.lg}"
    padding: 16px
  header:
    backgroundColor: "{colors.neutral}"
    textColor: "{colors.tertiary}"
    typography: "{typography.section-title}"
    padding: 16px 20px
  card:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.lg}"
    padding: 16px
  card-reminder:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.xl}"
    padding: 16px
  tile-reminder-chores:
    backgroundColor: "{colors.type.chores-50}"
    textColor: "{colors.type.chores-500}"
    rounded: "{rounded.lg}"
    size: 56px
  tile-reminder-appointment:
    backgroundColor: "{colors.type.appointment-50}"
    textColor: "{colors.type.appointment-500}"
    rounded: "{rounded.lg}"
    size: 56px
  tile-reminder-birthday:
    backgroundColor: "{colors.type.birthday-50}"
    textColor: "{colors.type.birthday-500}"
    rounded: "{rounded.lg}"
    size: 56px
  tile-reminder-renewal:
    backgroundColor: "{colors.type.renewal-50}"
    textColor: "{colors.type.renewal-500}"
    rounded: "{rounded.lg}"
    size: 56px
  tile-reminder-vaccine:
    backgroundColor: "{colors.type.vaccine-50}"
    textColor: "{colors.type.vaccine-500}"
    rounded: "{rounded.lg}"
    size: 56px
  tile-reminder-reimbursement:
    backgroundColor: "{colors.type.reimbursement-50}"
    textColor: "{colors.type.reimbursement-500}"
    rounded: "{rounded.lg}"
    size: 56px
  tile-reminder-custom:
    backgroundColor: "{colors.type.custom-50}"
    textColor: "{colors.type.custom-500}"
    rounded: "{rounded.lg}"
    size: 56px
  card-note-yellow:
    backgroundColor: "{colors.note.yellow-bg}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.xl}"
    padding: 16px
  card-note-pink:
    backgroundColor: "{colors.note.pink-bg}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.xl}"
    padding: 16px
  card-note-blue:
    backgroundColor: "{colors.note.blue-bg}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.xl}"
    padding: 16px
  card-note-green:
    backgroundColor: "{colors.note.green-bg}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.xl}"
    padding: 16px
  card-note-orange:
    backgroundColor: "{colors.note.orange-bg}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.xl}"
    padding: 16px
  tile-note-yellow:
    backgroundColor: "{colors.note.yellow-tile}"
    textColor: "{colors.note.yellow-icon}"
    rounded: "{rounded.lg}"
    size: 44px
  tile-note-pink:
    backgroundColor: "{colors.note.pink-tile}"
    textColor: "{colors.note.pink-icon}"
    rounded: "{rounded.lg}"
    size: 44px
  tile-note-blue:
    backgroundColor: "{colors.note.blue-tile}"
    textColor: "{colors.note.blue-icon}"
    rounded: "{rounded.lg}"
    size: 44px
  tile-note-green:
    backgroundColor: "{colors.note.green-tile}"
    textColor: "{colors.note.green-icon}"
    rounded: "{rounded.lg}"
    size: 44px
  tile-note-orange:
    backgroundColor: "{colors.note.orange-tile}"
    textColor: "{colors.note.orange-icon}"
    rounded: "{rounded.lg}"
    size: 44px
  chip-filter:
    backgroundColor: "{colors.surface-muted}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.full}"
    padding: 8px 14px
  chip-filter-selected:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    rounded: "{rounded.full}"
    padding: 8px 14px
  navigation-bar:
    backgroundColor: "{colors.neutral}"
    textColor: "{colors.secondary}"
    rounded: 0px
    height: 80px
  navigation-item-active:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    rounded: "{rounded.full}"
    size: 52px
  divider:
    backgroundColor: "{colors.border}"
    height: 1px
  empty-state:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.tertiary}"
    typography: "{typography.screen-title}"
    rounded: "{rounded.xl}"
    padding: 24px
  fab:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    rounded: "{rounded.full}"
    size: 56px
  bottom-sheet:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.tertiary}"
    rounded: "{rounded.xl}"
    padding: 24px
```

### Component map

The component kit lives in `packages/house_mira_core/lib/widgets/sand/`:

- **Primary button** → `SandPrimaryButton` ([source](@packages/house_mira_core/lib/widgets/sand/sand_primary_button.dart)):
  56px tall pill, `primary` fill, `surface` 16px bold label, leading icon 22px,
  10px icon-to-label gap, warm glow shadow, dims to 70% while loading and to
  `muted` when disabled.
- **Material button styles** → `sandPrimaryButtonStyle()` /
  `sandSecondaryButtonStyle()` ([source](@packages/house_mira_core/lib/widgets/sand/sand_button_style.dart)):
  the only sanctioned `ButtonStyle`s. Use them for `FilledButton`/`ElevatedButton`
  that need an `icon` constructor or a custom child and therefore cannot be a
  `SandPrimaryButton`. Primary = `primary` fill, `surface` label, 28px pill;
  secondary = `surface` fill, `sand600` label, 16px radius. Never call
  `.styleFrom` in a feature.
- **Header** → `SandHeader` ([source](@packages/house_mira_core/lib/widgets/sand/sand_header.dart)):
  40x40 white back button at 16px radius with a `border` outline, 16px gap,
  20px bold `tertiary` title, 56px trailing spacer for optical centering.
- **Text field** → `SandLabeledField` + `sandInputDecoration()`
  ([source](@packages/house_mira_core/lib/widgets/sand/sand_text_field.dart)):
  white fill, 16px radius, `border` outline that thickens to 1.5px on focus,
  18px prefix icon at `muted-strong`, label above at `label-small`/`muted`.
- **Social button** → `SandSocialButton` ([source](@packages/house_mira_core/lib/widgets/sand/sand_social_button.dart)):
  white 16px-radius tile with a `border` hairline and a 12px-blur warm shadow.
- **Tap wrapper** → `SandTappable` ([source](@packages/house_mira_core/lib/widgets/sand/sand_tappable.dart)):
  the only sanctioned way to make a custom control tappable — it supplies the
  ink ripple shape and one merged semantics node with a stable identifier.
- **Bottom navigation** → `MainShell` ([source](@lib/core/router/main_shell.dart)):
  80px `neutral` bar with a top `border` hairline, 52px `primary` circle behind
  the active icon, active label `sand700` at 12px, inactive `sand600`.

Card composition: white card, 1px `sand100`/`sand200` border, 16–24px radius,
16px padding. A reminder card adds a 56px type tile (16px radius, type-50 fill,
type-100 border, type-500 icon) with a 24px type-400 badge ringed in `surface`;
title 14 bold `sand700`, metadata 12 `sand400`. Notes use the same card shape
with a 24px radius and their tint from the note palette.

## Do's and Don'ts

**Do**

- Start every screen from `sand50`, then layer `surface` cards on top.
- Reach for a token name from this file before writing a hex value, and for
  `SandPalette` / `AppConstants` before writing a literal.
- Use `SandTappable` (or `SandSemantics`) for any hand-built control so the
  device test suite keeps its identifiers.
- Keep primary CTA labels 16px bold so the 4.55:1 contrast stays AA.
- Use `sand600` for primary-colored text; `sand700` for the darkest headings.
- Reuse the ramp: the same step of the same hue whenever a reminder type, role
  or accent appears in a new place.
- Verify a Portuguese string in the narrowest layout (320dp) before shipping.
- Compose Material buttons from `sandPrimaryButtonStyle()` /
  `sandSecondaryButtonStyle()` rather than writing a new style.

**Don't**

- Don't introduce a new family, a new grey, or a new accent hue. Two families
  and the documented ramps are the whole system.
- Don't read `Theme.of(context).colorScheme.primary` (or any other M3 role) in a
  feature widget, and don't use `Colors.*` or a `Color(0x...)` literal. Use
  `SandPalette`, `StatusColors`, `AccentColors`, `RoleColors` or
  `ReminderTypeColors`.
- Don't build dark-mode variants; the app is light-only until the dark scheme is
  designed and wired.
- Don't use Material `Card` for a sand card — its default elevation, margin and
  surface tint fight the shadow language. Compose `Material`/`Container`.
- Don't add a second primary button style. There is one pill, expressed by
  `SandPrimaryButton` or `sandPrimaryButtonStyle()`.
- Don't hardcode a user-visible string, a pixel radius, a font size, a font
  family or an odd layout gap.
- Don't rely on a reminder type color alone to carry meaning. The 12px type
  label measures 2.6–5.3:1 on its 100-level chip; the type name is always
  written out, and the color is decoration.
- Don't "fix" the disabled primary button's 1.93:1 contrast. WCAG 1.4.3
  exempts inactive controls; the dimmed fill is the point.

### Enforcement

`DESIGN.md` is checked, not just read:

- `python3 tool/check_design_tokens.py` walks every production Dart file and
  fails on a raw color literal, a named `Colors.*` (except `transparent`), a
  numeric radius or font size, a literal font family, or an odd layout gap.
  `python3 -m unittest tool.test_check_design_tokens -v` covers the guard.
- `python3 tool/check_feature_boundaries.py` keeps the palette import legal
  (`house_mira_core/theme/` is core, so every package may use it).
- `npx @google/design.md lint DESIGN.md` lints this file.
- All three run in `.github/workflows/ci.yml`.

Because the tokens are enforced, there is no known drift: a screen that used an
off-system hex, a Material default, a literal radius or a literal type size
would fail CI.

### Lint baseline

`npx @google/design.md lint DESIGN.md` reports **0 errors**. The warnings it
emits are expected and fall into three groups:

1. **Contrast on disabled or decorative pairs.** The disabled primary button
   (1.93:1, WCAG 1.4.3 exempts inactive controls) and the reminder/note icon
   tiles, whose color is decoration because the type or tint name is always
   written next to it.
2. **Orphaned ramp shades** that no component token references because the
   widget kit applies them directly (for example the `400` and `600` steps of
   each type ramp).
3. **`motion` is not a schema key.** The linter ignores it; the motion rules are
   prose-only and are enforced by review, not export.

A new error, or a warning outside those three groups, means this file has
drifted from the code.
