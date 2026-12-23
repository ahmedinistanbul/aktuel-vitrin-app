# Design baseline — measured 21 Dec 2026

Numbers taken from the code and from the rendered screens before any change, so
a later "after" can be compared with a real "before". Sources: `lib/design/vitrin_tokens.dart`,
`lib/ui/design/tokens.dart`, `lib/app/theme.dart`, and the goldens in
`test/goldens/images/` (360 and 390, UTC).

## 1. Type scale

Ten styles across seven sizes. The two duplicate sizes are weight-only variants.

| style | size | line height | weight | used for |
|---|---|---|---|---|
| display | 30 | 1.15 | 700 | basket total |
| h1 | 24 | 1.20 | 700 | detail page price |
| h2 | 20 | 1.25 | 700 | app bar title, product name |
| title | 16 | 1.30 | 700 | large price, section head |
| bodyStrong | 14 | 1.35 | 500 | card and row titles |
| body | 14 | 1.45 | 400 | running text |
| label | 12 | 1.40 | 400 | store, category, old price |
| caption | 11 | 1.40 | 400 | unit price, disclaimers |
| badge | 11 | 1.40 | 700 | discount and savings chips |
| navLabel | 10 | 1.20 | 500 | bottom navigation |

Step ratios: 30→24 = 1.25, 24→20 = 1.20, 20→16 = 1.25, 16→14 = 1.14,
14→12 = 1.17, 12→11 = 1.09, 11→10 = 1.10. The 16→14 and 12→11 steps are the
weak ones: 1.14 and 1.09 are close enough that they read as near-duplicates.

One scale, not two: the theme's `TextTheme` maps eleven Material names onto the
same seven sizes (`lib/app/theme.dart:48-60`), so the eight files that use
`theme.textTheme` and the five that use `VitrinType` resolve to identical values.

## 2. Spacing and radii

Insets: 4, 8, 12, 16, 24, 32 (six steps, ratios 2.00 / 1.50 / 1.33 / 1.50 / 1.33).
Radii: 8 (chips, badges), 10 (card add button), 12 (inputs), 16 (cards), 24 (sheets, pills).

Layout constants: app bar 56, status bar 24, bottom nav 64, page padding 16,
grid gap 12, card photo plate 100, two-line card title 38, minimum tap 48,
compact tap 32, sheet max height 82% of the screen.

Card width from those numbers: 360 → (360 − 32 − 12) / 2 = **158**;
390 → (390 − 32 − 12) / 2 = **173**.

## 3. Hierarchy

Distinct type steps on screen at once:

| screen | steps | largest → smallest |
|---|---|---|
| offers list (cards) | 5 | 16 price → 14 title → 12 category → 11 badge → 11 unit |
| product | 6 | 24 price → 20 title → 14 body → 12 label → 11 badge → 11 unit |
| filters sheet | 4 | 20 head → 14 apply button → 12 chip → 11 section label |
| search and saved rows | 4 | 16 price → 14 title → 12 meta → 10 nav |

Ratio of the largest to the smallest on a card: 16 / 11 = **1.45**. A screen
carries at most six steps, which is inside the five-to-seven range that reads as
one family.

## 4. Contrast (WCAG 2.1, computed from the token hex values)

| pair | ratio | AA normal (4.5) | AA large (3.0) |
|---|---|---|---|
| ink #1B2A24 on page #F7F6F1 | 13.83 | pass | pass |
| ink on surface #FFFFFF | 14.97 | pass | pass |
| muted #6B7A72 on surface | 4.51 | pass (barely) | pass |
| muted on page | 4.17 | **fail** | pass |
| faint #98A39C on surface (unit price, 11) | 2.61 | **fail** | **fail** |
| white on green #103D2C | 12.17 | pass | pass |
| green on lime #D5F65B (discount badge) | 9.94 | pass | pass |
| limeInk #0E7A45 on limeSoft #EFF8D6 | 4.90 | pass | pass |
| danger #B3261E on surface | 6.54 | pass | pass |
| disabledText #B3BAB4 on disabledFill #EDEBE3 | 1.66 | **fail** | **fail** |

Three findings: the unit price at 11sp in `faint` is the worst pair in the app
(2.61), `muted` on the page background misses normal-text AA by a little (4.17),
and the disabled label is below any threshold (1.66), which is normal for
disabled states but is worth stating rather than assuming.

### 4.1 What was changed (both text pairs, existing palette values only)

| token | before | after | ratio on surface | ratio on page |
|---|---|---|---|---|
| `muted` (label, old price, unit price, nav label) | #6B7A72 | **#4E7A63** (`greenMuted`) | 4.51 → **4.90** | 4.17 → **4.53** |
| `caption` (unit price at 11sp) | `faint` #98A39C, 2.61 | **`muted` #4E7A63** | 2.61 → **4.90** | 2.41 → **4.53** |
| `label` (12sp) | `muted` #6B7A72 | `muted` #4E7A63 | 4.51 → **4.90** | 4.17 → **4.53** |
| `navLabel` (10sp) | `faint` #98A39C | `muted` #4E7A63 | 2.61 → **4.90** | 2.41 → **4.53** |

No new colour was invented: #4E7A63 already exists in the ramp as
`VitrinColors.greenMuted`. It is the next existing value darker than #6B7A72 and
it is the one that clears 4.5:1 on both surfaces the text sits on. On the photo
plate (#F3F2EC) it reaches 4.37, which is why no text sits on the plate: the
unit price is on the white card, and the plate carries only the photo and its
placeholder glyph.

`faint` is now icons only (the image placeholder glyph), never text. The
disabled label pair (1.66) is unchanged: WCAG 1.4.3 exempts disabled controls,
and it is stated here rather than assumed.

`test/unit/contrast_test.dart` recomputes these ratios from the token hex
values, so a future palette edit that drops below 4.5 fails the build.

## 5. Motion

| duration | where |
|---|---|
| 40 ms | list stagger between cards |
| 120 ms | product photo fade-in |
| 150 ms | quick control transition |
| 200 ms | search debounce |
| 260 ms | normal transition |
| 400 / 1200 ms | network retry back-off (not animation) |

Four animation durations, all under 300 ms except the retry back-off, which is
not motion.

### 5.1 Reduce Motion (fixed)

The app now reads `MediaQuery.disableAnimations`. Nothing is removed from the
screen: every change still happens, it happens without a transition.

| surface | with motion | under Reduce Motion |
|---|---|---|
| product photo (`SafeProductImage`) | 120 ms fade-in | appears at once (`fadeInDuration: Duration.zero`) |
| any route push (offer detail, search, saved list, about, cheaper alternative) | `FadeUpwardsPageTransitionsBuilder` | `VitrinPageTransitionsBuilder` returns the child unwrapped: the screen lands in place, no slide, no fade |
| filters sheet (`showModalBottomSheet`) | Material slide-up | `AnimationStyle.noAnimation`: the sheet is there, no slide |
| offers list, search results, saved list, about | no entrance animation to begin with (no stagger, no `AnimatedSwitcher`, no `Hero`) | unchanged, because there was nothing to animate |

`Motion.reduced(context)` and `Motion.of(context, duration)` in
`lib/ui/design/tokens.dart` are the single place the flag is read, so a new
animation added later has one obvious source to respect.
`test/widget/reduce_motion_test.dart` drives the real platform flag and asserts
the photo fade is zero, the transitions builder hands the child through, and a
pushed route is already in place on the first frame.

## What this baseline is not

It is a reading of the current build, not a verdict. The five axes are measured
so that a change can be compared against them; the fixes themselves wait for the
shared scale the site is defining, so the app adopts one scale instead of
inventing a second.
