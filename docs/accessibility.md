# Accessibility

The app targets **WCAG 2.2 level AA** on Android and iOS. JIS X 8341-3:2016 follows WCAG 2.0, so meeting WCAG 2.2 AA also meets it. Accessibility is a design constraint: every screen state is checked by tests, and a change that breaks a check does not merge.

This file holds the audit, the decisions made from it, the plan that fixes it, and how accessibility is tested. Each fix PR updates the status of its items here.

## 1. Audit

Audited on `develop` at `1a5b8d5` (after PR #33), on 2026-12-05:

- **Semantics trees** of every screen state (what VoiceOver and TalkBack read), from widget tests.
- **A guideline matrix:** 15 states × 2 themes × 4 window sizes × 100%, 200% and 310% text × Bold Text, using Flutter's tap target, label and contrast guidelines plus an overflow check.
- **iOS simulator** (iPhone 17 Pro, iOS 27): Bold Text before and after.
- **Android emulator** (Pixel 8, API 36): the accessibility tree TalkBack reads, list → profile → repository.

VoiceOver itself could not be driven during the audit, so items marked "device check" still need a person with VoiceOver on. Screenshots and dumps are kept outside the repository.

Status: **Fail**, **Partial**, **Pass**, **Device check**, **Needs device check** (passes in code, still to confirm on a device), or **Fixed (PR)**. Severity: blocker, major, minor.

### A. Known issues

| # | Item | WCAG | Status | Evidence | Severity | Fix | PR |
| --- | --- | --- | --- | --- | --- | --- | --- |
| A1 | Screen announcement on push | 2.4.2, 4.1.2 | **Fixed (034, 041, 043)** | No semantics node has `namesRoute`. Screens have no app bar, so VoiceOver lands on "Back, button" with no screen name and TalkBack announces nothing. **034:** the screen titles name their routes: "People", the profile name ("Loading <login>'s profile" while it loads) and the repository name with its owner. A navigation test checks the route name on each screen, on the way in and back. **041:** the profile's error, not-found and rate-limit states had no route name; they now name it "<login>'s profile" (`profileScreenName`) without changing what is shown. **043:** the profile names its route "<login>'s profile" in every state, loading and loaded included, so the name does not change when the profile arrives; the profile name stays a heading, and the skeleton still says "Loading <login>'s profile". Every state of every screen is tested to have exactly one route name (§4). | Blocker | Mark each screen title as the route name: "People", the profile name, the repository name. | 034, 041, 043 |
| A2 | Bold Text (iOS) / font weight (Android) | 1.4.4 | Fixed (035) | With Bold Text on, `Text` sets `fontWeight: w700`, but every style pins `fontVariations` `wght` to 400 or 600 (`app_typography.dart`, `app_text_styles.dart`). On the simulator the status bar turns bold and the app is pixel-identical. Fixed: `AppTheme.light/dark(isBoldText:)` swaps in `AppTypography.boldTextTheme` and bold `AppTextStyles` when `MediaQuery.boldTextOf` is true; 700 is registered for both fonts. | Major | When `MediaQuery.boldTextOf` is true, `wght` 400 → 600 and 600 → 700; register 700 for both fonts. | 035 |
| A3 | Non-text contrast of tappable surfaces | 1.4.11 | Fixed (040) | Cards on the page are 1.08:1 (Day) and 1.10:1 (Night). What shows each surface is tappable: **user rows**, the arrow chip icon (7.95:1, pass); **SoftIconButton**, its icon (18.5:1, pass); **repo rows**, nothing (divider 1.24:1); **stat card**, not tappable, but looks like the cards that are. Fixed: repository rows end with the same `RowArrow` as user rows. | Minor | Repo rows get a trailing chevron like user rows. | 040 |

### B. Screen reader

| # | Item | WCAG | Status | Evidence | Severity | Fix | PR |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B4 | Swipe walk and focus order | 1.3.2, 2.4.3 | Device check | TalkBack tree. **List:** "Good evening", "People", "All users", "mojombo, opens profile, Button", …. **Profile:** "Back", "Avatar of mojombo", "Tom Preston-Werner", "@mojombo", "25,187 followers", "11 following", "66 repositories", "Repositories", the repository rows, the end of the list. **Repository:** "Back", "god", "mojombo", "Open in browser", "Reload", then GitHub's page. **034:** the profile avatar is no longer a stop, and the repository name and owner are one heading. | — | Covered by the items below. | 034 |
| B5 | One focus stop per row; decorative items excluded | 1.1.1, 1.3.1 | **Fixed (034)** | Rows are one node each; icons, dividers, skeleton bones and the backdrop are excluded. The profile avatar reads "Avatar of mojombo" plus the fallback letter ("M") while the image loads or fails. **034:** the profile avatar is decorative (excluded from semantics). | Minor | Profile avatar becomes decorative (excluded from semantics). | 034 |
| B6 | Numbers read in full | 1.3.1 | Fixed (039) | Stats read "25,187 followers" (pass). Stars read "3254 stars", with no grouping, because the plural has no `decimalPattern`. There is no separate language dot (pass). Fixed: `stars` uses `decimalPattern` in every `repoCard*Semantics` string. | Minor | Add `format: decimalPattern` to `stars` in the `repoCard*` strings. | 039 |
| B7 | Headings | 1.3.1, 2.4.6 | Pass | "People", "All users", the profile name, "Repositories" and the repository name are headings. | — | — | — |
| B8 | Focus after navigation and after back | 2.4.3 | Partial (034) | Focus after a push depends on A1. Flutter does not return screen reader focus to the opened row after back; it likely starts at the top. Scroll position is kept. **034:** after back, the revealed screen names its route again, so TalkBack announces it. Focus returning to the opened row still needs a device check. | Minor | Fix A1, then check on a device. Returning focus to the row has no reliable Flutter API. | 034 |
| B9 | Loading, errors and state changes announced once | 4.1.3 | Fixed (036) | Only the error message is a live region. Not announced: rate limit, empty, not found, loading more, the next-page error, and a reload (the progress bar has no semantics). Skeletons expose one "Loading" label with the bones excluded (pass). Fixed: every status is wrapped in `StateAnnouncement` (announced once on iOS, a live region until the text first changes on Android); the reload progress bar is labelled `commonLoading`. | Major | Announce each state once when it appears; label the reload progress bar. | 036 |
| B10 | Rate-limit countdown is not spoken every tick | 2.2.2, 4.1.3 | Pass | The countdown updates once a minute and is not a live region. A live region on that text would re-announce every minute on Android, so B9 must announce once instead. 036 keeps it: the rate limit is announced once, then again only when retry is ready. | — | Keep it this way in B9. | 036 |
| B11 | Repository skeleton hides the page from screen readers | 1.3.2, 4.1.2 | Fixed (036) | While the skeleton is up, the web view is still in the semantics tree next to "Loading". The skeleton's `ColoredBox` blocks taps, including during its 200 ms fade. Fixed: the web view is excluded from semantics until the first page finishes; then the fading skeleton is excluded and ignores taps. | Minor | Exclude the web view from semantics while the skeleton shows; stop blocking taps once the page has finished. | 036 |
| B12 | Labels for back, open in browser, reload, retry; disabled state | 4.1.2 | Pass | "Back", "Open in browser", "Reload", "Try again". Disabled buttons have an enabled state that is off, so they are announced as disabled. | — | — | — |

### C. Every age and confidence level

| # | Item | WCAG | Status | Evidence | Severity | Fix | PR |
| --- | --- | --- | --- | --- | --- | --- | --- |
| C13 | Large text: no overflow | 1.4.4, 1.4.10 | **Fixed (033)** | The profile and repository error, not-found and rate-limit messages overflowed on a landscape phone at 200% (by 32–128 px), and on phones and tablets at 310% (by up to 510 px). The user list passed everywhere. | Major | `StateMessage` scrolls when its height is bounded and it does not fit. | 033 |
| C13b | Large text: no truncated content | 1.4.4 | Fixed (038) | Logins, the profile name and repository names are cut to 1 line, the bio and descriptions to 3. At 200% on a small phone most logins are cut. The full text is only in screen reader labels. Fixed: above 130% text (`AppTextLines`) names take up to 2 lines and the bio and descriptions are never cut. | Major | Above 1.3× text: names up to 2 lines; bio and descriptions unlimited. | 038 |
| C13c | Very large text: words break mid-word | 1.4.4 | **Fixed (043)** | At 310% text (iOS AX5) on a 402 pt phone, rows keep the avatar, stars and arrow beside the text, so the text column is too narrow: words break mid-word ("mojomb/o", "chron/ic", "langua/ge") and the profile name is cut after 2 lines. **043:** above 200% text (`AppTextLines.stackedLayoutTextScale`) user and repository rows stack, so their text gets the full row width, and names have no line limit. The matrix fails any text cut with an ellipsis above 200%. Real-font tests (`*_real_font_test.dart`) load the bundled fonts and check that no login or repository word breaks mid-word at 310% on a 402 pt phone. A single word wider than the whole line (for example `mojombo.github.io` at 310%) still breaks. | Major | Above 200% text: rows stack; names have no line limit. | 043 |
| C14 | Plain language | 3.3.3 | Fixed (039) | "GitHub limit reached" is jargon. "No users to show." and "{login} wasn't found." give no next step. An invalid repository path says "Try again" with no button. Fixed (strings need review): the rate limit, empty list, not found and load errors say what happened and what to do next; an invalid repository path has its own message (`repoDetailInvalidPath`) that says to go back. | Major (invalid path), minor | New strings that say what happened and what to do next; retry wherever it can work. | 039 |
| C15 | Tap targets and gestures | 2.5.8 | Pass | Tap target guidelines pass in every variant; icon buttons are 48 dp with an 8 dp gap; every action has a visible control. | — | — | — |
| C16 | Contrast | 1.4.3, 1.4.11 | Fixed (040) | The text contrast guideline passes everywhere, including on the backdrop. The progress bar is 5.9:1 (Day) and 13:1 (Night). The focus overlay is 1.29:1 (Day) and 1.40:1 (Night): see C20. Disabled controls are exempt. Fixed with C20: the focus indicator is now the `primary` ring. | See C20 | — | 040 |
| C17 | Color is never the only signal | 1.4.1 | Pass | Stars have a count, the language is text, errors have text and an icon, and the disabled state is in semantics. | — | — | — |
| C18 | Reduce motion | 2.3.3 (AAA), 2.2.2 | Partial | Shimmer and the skeleton fade respect it. Page transitions, the theme cross-fade (200 ms), the indeterminate progress bar and ink ripples still move. | Minor | No page or theme animation when animations are disabled. | Later |
| C19 | iOS Increase Contrast and Smart Invert | — | Info | No high-contrast theme, so Increase Contrast changes nothing. Smart Invert inverts avatars, because Flutter draws one surface and cannot exclude images. | Minor | High-contrast theme. | Later |
| C20 | Keyboard and switch access | 2.4.7, 1.4.11 | Fixed (040) | Every action is reachable and Enter/Space activate it, but the only focus indicator is a 12% overlay (about 1.3:1). Fixed: `FocusRing` draws a 2 dp `primary` ring (≥ 4.5:1) on tappable `SurfaceCard`s, `SoftIconButton` and repository rows while keyboard focus is on them. | Major | A 2 dp `primary` focus ring (≥ 3:1) on `SurfaceCard`, repo rows and `SoftIconButton`. | 040 |

### D. Tests

| # | Item | Status | Evidence | Severity | Fix | PR |
| --- | --- | --- | --- | --- | --- | --- |
| D21 | Guideline tests on every screen and state | **Fixed (033)** | Each screen checked only its loaded state, in Day, on one phone, at 100% text, though design system §11 asked for more. | Major | Shared helper (§4) on every state of every screen. | 033 |
| D22 | On-device integration test | Fixed (037) | No `integration_test`. Fixed: `integration_test/app_flow_test.dart`, run by `.github/workflows/integration.yml` on every pull request; text contrast stays in the matrix (§4). It covers the app's screens and navigation with fake repositories and a fake web view; the live BFF is not part of it. | Major | One test walks list → profile → repository → back against fake repositories and a fake web view, checking the guidelines and the route name on each screen. CI runs it on an Android emulator (ubuntu) and an iOS simulator (macOS) for every pull request, not as a required check yet. | 037 |

### E. Also found

| # | Item | WCAG | Status | Evidence | Severity | Fix | PR |
| --- | --- | --- | --- | --- | --- | --- | --- |
| E1 | App name | 3.2.4 | Fixed (039) | The Android label is `github_client_flutter` (TalkBack reads the underscores) and the iOS display name is "Github Client Flutter"; inside the app it is "GitHub Client". Fixed: "GitHub Client" as the Android label and the iOS display and bundle name. | Minor | "GitHub Client" everywhere. | 039 |
| E2 | Repository heading order | 2.4.3 | **Fixed (034)** | In the widget test the owner is read before the repository name; on the Android emulator the order is right. **034:** the name and owner are one heading node, so the order no longer depends on layout. | Minor | One heading node for the name and owner. | 034 |
| E3 | Repository row label | 1.3.1 | Fixed (039) | The label skips the visible "Updated …" and reads doubled punctuation ("parser.,"). Fixed: the label ends with the visible update line and drops the description's final period. | Minor | Add the update time; drop a trailing period from the description. | 039 |
| E4 | Language of the content | 3.1.1 | **Fixed (043)** | The app is English only. A semantics node with no language is read in the phone's language, so a phone set to Japanese reads the English labels with a Japanese voice. The app locale (`en`) reaches Android's accessibility bridge only once, when the app starts, and is dropped if the bridge is not attached yet, so the nodes had no language. **043:** `AppSemanticsLocale` (`lib/app/app_semantics_locale.dart`), set as `MaterialApp.router`'s `builder`, wraps the app in `Semantics(localeForSubtree:)` with the resolved app locale (`Localizations.localeOf`, `en` today). Every semantics node gets that locale, and both platform bridges pass it to the screen reader as the node's language. Every screen state is tested to mark its labels English (§4). | Minor | Mark all app content with the app locale for assistive technology. | 039, 041, 043 |

## 2. Decisions

Approved by the owner on 2026-12-05:

- **Bold Text:** when `MediaQuery.boldTextOf` is true, `wght` 400 → 600 and 600 → 700. 700 is registered in `pubspec.yaml` for both fonts.
- **Focus:** a 2 dp `primary` focus ring (≥ 3:1) on `SurfaceCard`, repo rows and `SoftIconButton`. Repo rows get a trailing chevron like user rows.
- **Large text** (text scale > 1.3): names up to 2 lines; bio and descriptions unlimited. Above 2.0: rows stack and names are unlimited (043).
- **Profile avatar:** decorative, excluded from semantics.
- **App name:** "GitHub Client" everywhere (Android label, iOS display name).
- **Copy:** new strings are drafted in PR 039 and reviewed there.
- **Integration test:** `integration_test`, run in CI on an Android emulator (ubuntu) and an iOS simulator (macOS) for every pull request (§4). Not a required check yet.
- **Route names** (2026-12-06): the profile names its route "<login>'s profile" (`profileScreenName`) in every state, so the name does not change when the profile loads.

## 3. Plan

| PR | Branch | Items | Status |
| --- | --- | --- | --- |
| 033 | `test/033-a11y-test-harness` | This file, the shared guideline test helper (D21), `StateMessage` overflow (C13) | Done (#34) |
| 034 | `feature/034-screen-announcements` | A1, B4, B5, B8, E2 | In review (#35) |
| 035 | `feature/035-bold-text` | A2 | In review (#36) |
| 036 | `feature/036-status-announcements` | B9, B10, B11 | In review (#37) |
| 037 | `test/037-integration-flow` | D22 | In review (#38) |
| 038 | `feature/038-large-text-wrapping` | C13b | In review (#39) |
| 039 | `fix/039-a11y-copy` | C14, B6, E1, E3, E4 | In review (#40) |
| 040 | `feature/040-focus-indicator` | C20, A3, C16 | In review (#41) |
| 041 | `fix/041-a11y-review-fixes` | A1, E4, D22 | In review (#42) |
| 043 | `fix/043-a11y-device-fixes` | A1, E4, C13c | In review |
| Later, optional | reduce motion | C18 | — |
| Later | high-contrast theme | C19 | Not now |

## 4. How accessibility is tested

### Guideline matrix (every screen state)

`test/helpers/accessibility_guidelines.dart` adds one widget test per variant for a screen state:

```dart
testAccessibilityGuidelines('rate limit', (tester, themeMode) async {
  stubRateLimit();
  await pumpScreen(tester, themeMode: themeMode);
  await tester.pump();
});
```

- **Variants** (50 per state): Day and Night × five windows (360×640, 640×360, 412×915, 915×412, 1280×800) × 100%, 200% and 310% text, with Bold Text at 100% and 200%. 310% is the largest iOS accessibility size; Android stops at 200%.
- **Checks:** no exception during the pump (overflow included), then `androidTapTargetGuideline`, `iOSTapTargetGuideline`, `labeledTapTargetGuideline` and `textContrastGuideline`.
- The variant sets the window and the platform text settings (`textScaleFactorTestValue`, `accessibilityFeaturesTestValue`) and resets them after the test, so screens read them through `MediaQuery` as they do on a device.
- **States covered:** user list (loading, loaded, loading more, next-page error, next-page rate limit, error, empty, rate limit), profile (loading, loaded, no repositories, error, not found, rate limit), repository (first load, loaded, reloading, error, invalid path).
- A new screen or state adds a `testAccessibilityGuidelines` call in its screen test.
- At 310% text each variant also fails if any text is cut with an ellipsis (`expectNoTextCutWithEllipsis`). One-line text clipped without an ellipsis is left out, because the test font draws every glyph 1 em wide and would fail text that fits with the app's fonts. Real-font tests (`test/helpers/real_fonts.dart`) load the bundled fonts to check that rows do not break words mid-word.
- Each state also gets one test per window that exactly one semantics node names the route (`expectNamesRouteOnce`), so no state opens without a screen name or with two.
- Each state also gets one test that every labelled semantics node is marked English (`expectLabelsMarkedEnglish`), so screen readers use an English voice on a phone set to another language. `test/app/app_test.dart` checks the same for the whole app with the phone's locale set to Japanese.
- Each state also asserts that it reached that state (for example the error text is shown), so a stub that lands on another state fails instead of checking the wrong screen.
- The guidelines check what is on screen. States whose content starts below the fold scroll to it first (the user list's next-page states); other content below the fold is covered at sizes where it fits.

### Semantics tests

Widget tests assert semantics directly where the guidelines cannot: labels (`find.bySemanticsLabel`), headings, live regions and enabled state (`isSemantics(...)`), and that decorative widgets are excluded.

### On-device integration test

It checks the app's screens and navigation on a real emulator or simulator; it uses fake repositories and a fake web view, so the live BFF is not part of it.

`integration_test/app_flow_test.dart` runs the real app on an Android emulator or iOS simulator with fake repositories and a fake web view (no network). It walks list → profile → repository → back to profile → back to list and checks, on each screen:

- the route name screen readers announce (`namesRoute`), also after going back;
- that every label is marked English;
- `androidTapTargetGuideline`, `iOSTapTargetGuideline` and `labeledTapTargetGuideline`, and that no exception was thrown;
- that going back does not fetch the users or the profile again.

Text contrast is left to the matrix: on the Android emulator `textContrastGuideline` sampled backdrop pixels instead of the text and failed on readable text.

Run it with `flutter test integration_test -d <device>`. CI runs it on every pull request (`.github/workflows/integration.yml`): an Android emulator (API 35) on ubuntu and an iPhone simulator on macOS. It is not a required check yet.

### What tests cannot check

- What VoiceOver and TalkBack actually say, and where focus lands after navigation.
- Platform settings that Flutter does not pass to `MediaQuery`, such as Smart Invert.
- GitHub's own page inside the web view.

Before release, walk list → profile → repository → back with VoiceOver (iOS) and TalkBack (Android), at the largest text size and with Bold Text on, in both themes.
