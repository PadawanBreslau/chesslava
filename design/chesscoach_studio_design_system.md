---
name: "ChessCoach Studio"
description: "An editorial terracotta light-mode design system for an internal chess coaching puzzle library and printable worksheet builder."
---

## Overview

ChessCoach Studio is a clean, focused internal tool built for chess coaches who curate tactic puzzles from a large database, organize them into custom lesson lists, inspect individual positions, and export printable worksheets.

The visual direction pairs warm **Editorial Terracotta** accents with crisp, high-legibility paper-like surfaces. The interface is deliberately restrained—low-contrast borders, tonal surface steps, and generous breathing room keep hundreds of chessboard positions scannable without visual fatigue.

## Colors

The palette pairs a warm terracotta primary (`#88260F` / `#A83D24`) with a deep slate-teal secondary (`#356476`) over warm ivory-tinted surfaces (`#FFF8F6`).

- **Primary:** Used for primary actions (Create List, Export Printable, active filter states).
- **Secondary:** Used for list-building badges, worksheet counters, and secondary actions.
- **Board Squares:** Dedicated warm ivory (`#F6EFEA`) and muted terracotta-clay (`#C89B84`) squares keep 2D chess diagrams crisp and gentle on the eyes during long curation sessions.

```yaml
colors:
  board-light: "#F6EFEA"
  board-dark: "#C89B84"
  board-highlight: "#E9C46A"
  success: "#1B6B44"
  on-success: "#FFFFFF"
  warning: "#9A5B13"
  on-warning: "#FFFFFF"
  light:
    primary: "#88260F"
    on-primary: "#FFFFFF"
    primary-container: "#A83D24"
    on-primary-container: "#FFD2C7"
    secondary: "#356476"
    on-secondary: "#FFFFFF"
    secondary-container: "#BAEAFE"
    on-secondary-container: "#1A4C5D"
    tertiary: "#004F67"
    on-tertiary: "#FFFFFF"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FFF8F6"
    on-background: "#241916"
    surface: "#FFF8F6"
    surface-dim: "#EBD5D1"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#FFF0ED"
    surface-container: "#FFE9E4"
    surface-container-high: "#F9E3DF"
    surface-container-highest: "#F3DED9"
    on-surface: "#241916"
    surface-variant: "#FCDBD4"
    on-surface-variant: "#57423D"
    outline: "#8B716B"
    outline-variant: "#DEC0B9"
    inverse-surface: "#3A2D2A"
    inverse-on-surface: "#FFEDE9"
  dark:
    primary: "#FFB4A3"
    on-primary: "#621000"
    primary-container: "#A83D24"
    on-primary-container: "#FFD2C7"
    secondary: "#9ECEE1"
    on-secondary: "#003544"
    secondary-container: "#1D4F5F"
    on-secondary-container: "#BAEAFE"
    tertiary: "#85D0F2"
    on-tertiary: "#003546"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#1B110E"
    on-background: "#F3DED9"
    surface: "#1B110E"
    surface-dim: "#160C09"
    surface-bright: "#443633"
    surface-container-lowest: "#160C09"
    surface-container-low: "#241916"
    surface-container: "#281D1A"
    surface-container-high: "#332724"
    surface-container-highest: "#3F322F"
    on-surface: "#F3DED9"
    surface-variant: "#57423D"
    on-surface-variant: "#DEC0B9"
    outline: "#A68B84"
    outline-variant: "#57423D"
    inverse-surface: "#F3DED9"
    inverse-on-surface: "#3A2D2A"
```

## Typography

**Plus Jakarta Sans** anchors headings and section titles with geometric clarity, **Inter** handles dense filter controls and puzzle metadata at small sizes, and **JetBrains Mono** renders Elo ratings, puzzle IDs, algebraic moves, and FEN strings with `tabular-nums`.

```yaml
typography:
  display-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.25px
  headline-lg-mobile:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: -0.15px
  headline-sm:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.1px
  title-md:
    fontFamily: "Plus Jakarta Sans"
    fontSize: 15px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Inter"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Inter"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Inter"
    fontSize: 13px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Inter"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.3px
  mono-sm:
    fontFamily: "JetBrains Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Desktop-first workspace (`1280px+`) using a persistent 260px left filter & list sidebar paired with a fluid main puzzle grid (3–4 columns depending on viewport width) and a sticky top target-list action bar. Built on a strict 4px/8px grid.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 32px
  page-margin: 24px
```

## Elevation & Depth

Flat tonal layers with low-contrast 1px `outline-variant` borders. Cards sit on `surface-container-lowest` (`#FFFFFF`) against a `surface` (`#FFF8F6`) canvas, using subtle border-color shifts on hover or selection rather than heavy drop shadows. Modals and drawers use a clean scrim and a crisp 1px border.

## Shapes

Pill controls (`9999px`) for buttons, filter chips, and rating badges paired with `12px` (`md`) puzzle cards and `8px` (`DEFAULT`) inner chessboard frames.

```yaml
rounded:
  sm: 4px
  DEFAULT: 8px
  md: 12px
  lg: 16px
  full: 9999px
```

## Motion & Micro-interaction

Snappy, low-distraction transitions suited for rapid puzzle selection. Hover states and checkbox selections resolve in `100ms`; position inspector drawers enter smoothly in `200ms`.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone:** Direct, practical, coach-to-coach. No marketing fluff.
- **Capitalisation:** Sentence case for headings, labels, and buttons ("Export printable", "Add to list", "Clear filters").
- **Terminology:** Use "Puzzle", "List" (or "Worksheet"), "Motif", "Rating", and "Position".
- **Numbers:** Always use `tabular-nums` for puzzle IDs (`#48291`), Elo ratings (`1450`), and puzzle counts (`12 puzzles`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
