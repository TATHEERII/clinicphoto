# Onboarding Polish — Implementation Plan

**Package:** `packages/posto_onboarding_template`  
**Total Slices:** 152  
**Phases:** 8  
**Strategy:** Slice-by-slice execution. Each slice is atomic, testable, and independently reviewable. Execute one slice at a time, verify, then proceed.

**Organization:** Pages as top-level sections, features as sub-sections with slice numbers.

---

## PHASE 1: Foundation Utilities (Slices 1–20)

**Goal:** Lay architectural groundwork. Zero changes to existing onboarding UI.

---

### Utility: Platform Detection
- **Slice 1:** `lib/src/core/platform_detector.dart` — `AppPlatform` enum + `PlatformDetector` class with `current`, `isDesktop`, `isMobile`, `isWeb` getters.
- **Slice 2:** `lib/src/core/responsive_metrics.dart` — `ResponsiveMetrics` class: `horizontalPadding`, `gridCrossAxisCount`, `useSideBySideLayout`, `maxContentWidth`.

---

### Utility: Platform Configuration
- **Slice 3:** `lib/src/core/onboarding_config.dart` — Abstract `OnboardingPlatformConfig` + `AndroidOnboardingConfig`, `WindowsOnboardingConfig`, `WebOnboardingConfig`. `OnboardingConfigFactory.create()`.
- **Slice 4:** `lib/src/core/onboarding_step.dart` — `OnboardingStep` enum: `language`, `accountDetails`, `businessType`, `operatorSetup`, `complete`.

---

### Utility: State Management
- **Slice 5:** `lib/src/core/onboarding_state.dart` — `OnboardingState` immutable class with `final` fields, `copyWith()`, `==` and `hashCode`. Fields: `orgName`, `fullName`, `phone`, `email`, `password` (transient), `language`, `businessType`, `isSoloOperator`, `step` (`OnboardingStep`), `termsAccepted`.
- **Slice 6:** `lib/src/core/onboarding_notifier.dart` — `onboardingStateProvider` `StateNotifierProvider`. `OnboardingNotifier` with update methods, `nextStep()` with field validation, `goToStep()`, `reset()` (clears password).
- **Slice 7:** `lib/src/core/onboarding_result.dart` — `OnboardingResult` typed class: `businessType`, `isMultiOperator`, `language`, `selectedFeatures`, `platform`.
- **Slice 8:** `lib/src/core/template_app.dart` — Verify `ProviderScope` wrapping. Add `OnboardingCompleteCallback` typedef: `void Function(OnboardingResult result)`.

---

### Utility: Layout Widgets
- **Slice 9:** `lib/src/widgets/responsive_container.dart` — `ResponsiveContainer` constrains max-width on desktop, full-width padding on mobile. Supports `useSliver` for pull-to-refresh.
- **Slice 10:** `lib/src/widgets/platform_adaptive_grid.dart` — `PlatformAdaptiveGrid`: 1 column mobile, 2 tablet, 3 desktop.
- **Slice 11:** `lib/src/widgets/side_by_side_layout.dart` — `SideBySideLayout`: Row on wide screens, Column on narrow. Configurable `splitRatio`.
- **Slice 12:** `lib/src/widgets/adaptive_app_bar.dart` — `AdaptiveAppBar`: 72px height on desktop, standard on mobile. Larger title font on desktop.
- **Slice 13:** `lib/src/widgets/hover_card.dart` — `HoverCard` with elevation animation on mouse enter/exit. Desktop only.

---

### Utility: Constants & Storage
- **Slice 14:** `lib/src/core/onboarding_constants.dart` — `OnboardingConstants` class: spacing, sizing, animation values.
- **Slice 15:** `packages/posto_onboarding_template/pubspec.yaml` — Add `flutter_secure_storage: ^9.0.0`.
- **Slice 16:** `lib/src/services/secure_draft_storage.dart` — `SecureDraftStorage` using `FlutterSecureStorage`: `saveDraft`, `getDraft`, `clearDraft`.
- **Slice 17:** `lib/src/models/signup_draft_model.dart` — `SignupDraft` model with `toMap`/`fromMap`. **No password field.**
- **Slice 18:** `lib/src/utils/secure_prefs.dart` — `SecurePrefs` wrapper around `FlutterSecureStorage` mimicking `SharedPreferences` API.

---

### Utility: Web Conditional Imports
- **Slice 19:** Create `lib/src/core/web_meta_tags_stub.dart` and `lib/src/core/web_meta_tags_web.dart` — Conditional import: stub for non-web, web implementation using `dart:html`.
- **Slice 20:** Create `lib/src/core/web_router_helper_stub.dart` and `lib/src/core/web_router_helper_web.dart` — Conditional import: stub for non-web, web implementation using `dart:html`.

---

### Utility: Barrel Exports
- **Slice 21:** `lib/posto_onboarding_template.dart` — Export all new files: `platform_detector`, `responsive_metrics`, `onboarding_config`, `onboarding_state`, `onboarding_notifier`, `onboarding_result`, `onboarding_constants`, `responsive_container`, `platform_adaptive_grid`, `side_by_side_layout`, `adaptive_app_bar`, `hover_card`, `secure_draft_storage`, `signup_draft_model`, `secure_prefs`, `web_meta_tags`, `web_router_helper`.

---

## PHASE 2: AuthGate & Language Selection (Slices 22–35)

**Goal:** Unified language flow, platform-aware auth routing.

---

### Page: AuthGate (`lib/src/auth/auth_gate.dart`)
- **Slice 22:** Remove `_FirstLaunchLanguagePage` widget. Navigate to `OnboardingLanguagePage(isFirstLaunch: true)` on first launch.
- **Slice 23:** Add `PopScope` callback for Android physical back button during auth flow.
- **Slice 24:** Add `SystemChrome.setSystemUIOverlayStyle` for dark status bar text on white backgrounds (Android).
- **Slice 25:** Polish loading screen: replace plain `CircularProgressIndicator` with branded loader using app colors.
- **Slice 26:** All `Navigator.pushReplacementNamed` → `Navigator.pushReplacement` + `createPlatformPageRoute`.

---

### Page: OnboardingLanguagePage (`lib/src/onboarding/onboarding_language_page.dart`)
- **Slice 27:** Merge old `LanguageSelectionPage` and `_FirstLaunchLanguagePage` into unified `OnboardingLanguagePage`. Add `bool isFirstLaunch` and `VoidCallback? onComplete`.
- **Slice 28:** Add `SideBySideLayout` on desktop: illustration left, language cards right. Mobile: stacked icon + cards.
- **Slice 29:** Add `HapticHelper.lightImpact()` on language selection (mobile).
- **Slice 30:** Wrap in `ResponsiveContainer` and `AdaptiveAppBar`.

---

### Deprecation & Cleanup
- **Slice 31:** Mark old `LanguageSelectionPage` (in `onboarding/language_selection_page.dart`) as `@Deprecated('Use OnboardingLanguagePage instead')`.
- **Slice 32:** Archive old `lib/src/auth/signup_page.dart` → `lib/src/auth/archived/signup_page_old.dart`. Remove from exports.
- **Slice 33:** Update `lib/src/auth/signup_page.dart` references in other files to point to new `OnboardingAccountPage`.

---

## PHASE 3: Signup / Account Details (Slices 34–50)

**Goal:** Riverpod-driven signup, responsive form, secure draft.

---

### Page: OnboardingAccountPage (`lib/src/onboarding/onboarding_account_page.dart`)
- **Slice 34:** Create new `OnboardingAccountPage` (refactored `SignUpPage`). Reads/writes `onboardingStateProvider`. No constructor parameters for form data.
- **Slice 35:** Update `AuthService.createOrganizationAfterSignUp` to read `orgName`, `businessType`, `language` from `onboardingStateProvider` instead of parameters.
- **Slice 36:** Wrap entire form in `ResponsiveContainer`. Desktop: use `SideBySideLayout` with illustration left, form right.
- **Slice 37:** Add `AdaptiveAppBar`.
- **Slice 38:** Replace `AnimatableCard` with `PlatformCard` (if any selection cards exist).
- **Slice 39:** Add `SecureDraftStorage` integration: save draft on field change, restore on init. **Exclude password.**
- **Slice 40:** Add `HapticHelper.selectionClick()` on any card taps (mobile).
- **Slice 41:** Add `FormFieldGroup` widget for "Admin Account" divider section.
- **Slice 42:** Replace hardcoded error strings with `l10n.get(...)`. Add missing localization keys.
- **Slice 43:** Add `FocusScope.of(context).unfocus()` before navigation back to login.
- **Slice 44:** Add `OnboardingKeyboardActions` wrapper: Enter submits, Escape goes back.

---

### Page: ContinueOnboardingPage (`lib/src/auth/continue_onboarding_page.dart`)
- **Slice 45:** Update to read draft from `SecureDraftStorage`. Populate `OnboardingState`. Navigate to `BusinessTypePage` without parameters.
- **Slice 46:** Wrap in `ResponsiveContainer` + `AdaptiveAppBar`.
- **Slice 47:** Password field left empty (not restored from draft).

---

## PHASE 4: Business Type Selection (Slices 48–60)

**Goal:** Responsive grid, platform cards, side-by-side desktop.

---

### Page: BusinessTypePage (`lib/src/onboarding/business_type_page.dart`)
- **Slice 48:** Remove all constructor data parameters. Read state from `onboardingStateProvider`. Write `businessType` and call `nextStep()`.
- **Slice 49:** Replace module card list with `PlatformAdaptiveGrid`.
- **Slice 50:** On desktop: use `SideBySideLayout` with illustration/assets left, grid right.
- **Slice 51:** Replace `AnimatableCard` with `PlatformCard`.
- **Slice 52:** Add `HapticHelper.selectionClick()` on module tap (mobile).
- **Slice 53:** Add `CursorHelper.withPointer` to all cards (desktop pointer cursor).
- **Slice 54:** Wrap in `ResponsiveContainer` + `AdaptiveAppBar`.
- **Slice 55:** Add `OnboardingKeyboardActions`: Enter continues, Escape goes back.
- **Slice 56:** Add `bool isLoadingModules` state with `ShimmerLoading` placeholders.
- **Slice 57:** Update `StepIndicator` spacing for desktop (larger labels, more whitespace).

---

## PHASE 5: Operator Selection (Slices 58–70)

**Goal:** Responsive, side-by-side desktop, completion flow.

---

### Page: OperatorSelectionPage (`lib/src/onboarding/operator_selection_page.dart`)
- **Slice 58:** Remove all constructor parameters. Read state from `onboardingStateProvider`. Write `isSoloOperator` and proceed.
- **Slice 59:** Remove all `SharedPreferences` draft logic (state is Riverpod).
- **Slice 60:** Wrap in `ResponsiveContainer`. Desktop: 1.5x spacing.
- **Slice 61:** On desktop: use `SideBySideLayout` with illustration left, operator cards right.
- **Slice 62:** Replace `AnimatableCard` with `PlatformCard`.
- **Slice 63:** Add `HapticHelper.selectionClick()` on operator tap (mobile).
- **Slice 64:** Replace full-screen loading overlay with inline `LinearProgressIndicator` in `CustomButton` (use existing `isLoading` prop).
- **Slice 65:** Add `CursorHelper.withPointer` to cards (desktop).
- **Slice 66:** Wrap in `AdaptiveAppBar`.
- **Slice 67:** Add `OnboardingKeyboardActions`: Enter continues, Escape goes back.

---

### Completion Flow
- **Slice 68:** Create `lib/src/onboarding/onboarding_complete_page.dart` — `SuccessAnimation` + welcome message.
- **Slice 69:** Add `/onboarding-complete` route to `template_app.dart` `buildRoutes()`.
- **Slice 70:** After successful workspace creation in `OperatorSelectionPage`, navigate to `/onboarding-complete`.
- **Slice 71:** Add 3-second `Timer` on complete page, then auto-navigate to `/dashboard`.
- **Slice 72:** Call `onOnboardingComplete(OnboardingResult(...))` callback after successful org creation.

---

## PHASE 6: Auth Pages — Login, Reset, Verify, Org Select (Slices 73–88)

**Goal:** All auth pages responsive and platform-aware.

---

### Page: LoginPage (`lib/src/auth/login_page.dart`)
- **Slice 73:** Wrap in `ResponsiveContainer`.
- **Slice 74:** Replace `AppBar` with `AdaptiveAppBar`.
- **Slice 75:** Add `PlatformSupportContact` for "Need Help?" link (WhatsApp on mobile, email on desktop/web).
- **Slice 76:** Add `OnboardingKeyboardActions`: Enter submits, focus moves between fields.
- **Slice 77:** Add `FocusTraversalGroup` for logical Tab order (desktop).

---

### Page: ResetPasswordPage (`lib/src/auth/reset_password_page.dart`)
- **Slice 78:** Wrap in `ResponsiveContainer` + `AdaptiveAppBar`.
- **Slice 79:** Add `PlatformSupportContact` for help link.
- **Slice 80:** Add `FocusTraversalGroup` for desktop keyboard navigation.

---

### Page: VerificationPromptPage (`lib/src/auth/verification_prompt_page.dart`)
- **Slice 81:** Wrap in `ResponsiveContainer` + `AdaptiveAppBar`.
- **Slice 82:** Add `PlatformSupportContact` for help link.

---

### Page: ContinueOnboardingPage (Auth)
- **Slice 83:** Wrap in `ResponsiveContainer` + `AdaptiveAppBar`. (Already partially done in Phase 3; add app bar here.)

---

### Page: OrgSelectPage (`lib/src/auth/org_select_page.dart`)
- **Slice 84:** Wrap in `ResponsiveContainer`. Org cards use `PlatformAdaptiveGrid` if many orgs.
- **Slice 85:** Replace `AppBar` with `AdaptiveAppBar`.
- **Slice 86:** Add `FocusTraversalGroup` for desktop.

---

### Android-Specific: Auth Pages
- **Slice 87:** Add `PopScope` to all auth pages: prevent accidental back navigation during auth flow (Android).
- **Slice 88:** Add `SystemChrome.setSystemUIOverlayStyle` to all auth pages (dark status bar text).

---

## PHASE 7: Edge & Dashboard Pages (Slices 89–100)

**Goal:** Edge-case pages get platform treatment.

---

### Page: EmailConfirmedPage (`lib/src/auth/email_confirmed_page.dart`)
- **Slice 89:** Wrap in `ResponsiveContainer` + `AdaptiveAppBar`.
- **Slice 90:** Add `PlatformSupportContact` for help link.

---

### Page: EmptyDashboardPage (`lib/src/dashboard/empty_dashboard_page.dart`)
- **Slice 91:** Wrap in `ResponsiveContainer`.
- **Slice 92:** Replace `AppBar` with `AdaptiveAppBar` (if applicable).
- **Slice 93:** Add illustration placeholder if desktop (side-by-side layout).

---

### Page: SuspendedTenantPage (inside `template_app.dart`)
- **Slice 94:** Extract `_SuspendedTenantPage` to own file: `lib/src/auth/suspended_tenant_page.dart`.
- **Slice 95:** Wrap in `ResponsiveContainer` + `AdaptiveAppBar`.
- **Slice 96:** Add `PlatformSupportContact` for support link.
- **Slice 97:** Add `FocusTraversalGroup` for desktop.

---

### Web-Specific: Meta & PWA
- **Slice 98:** `web/index.html` — Update `<meta name="theme-color">`, viewport settings, and PWA manifest references.
- **Slice 99:** Use `WebMetaTags` (conditional import) to update page title and meta description per auth/onboarding step.
- **Slice 100:** Add PWA install prompt handler: `web_install_prompt.dart` with `beforeinstallprompt` event capture and custom install button.

---

## PHASE 8: Shared Widgets Polish (Slices 101–115)

**Goal:** Platform-aware shared components.

---

### Widget: CustomTextField (`lib/src/widgets/custom_text_field.dart`)
- **Slice 101:** Add `AutofillHints.email` and `AutofillHints.password` based on field type.
- **Slice 102:** Implement press-and-hold password reveal on mobile (`onLongPressStart`/`onLongPressEnd`), click toggle on desktop (`onTap`).
- **Slice 103:** Add `AnimatedSize` + `FadeTransition` for error text animation.
- **Slice 104:** Stronger focus border animation on desktop using `FocusNode` listener.

---

### Widget: CustomButton (`lib/src/widgets/custom_button.dart`)
- **Slice 105:** Wrap button container in `AnimatedContainer` for press scale animation.

---

### Widget: StepIndicator (`lib/src/widgets/step_indicator.dart`)
- **Slice 106:** Animate connector lines and circles with `AnimatedContainer`.
- **Slice 107:** Desktop: larger spacing and label typography. Mobile: compact.

---

### Widget: AnimatableCard (`lib/src/widgets/animatable_card.dart`)
- **Slice 108:** Migrate from `GestureDetector` to `InkWell` + `Ink` for Material ripple effect on Android.
- **Slice 109:** Wrap gesture detector with `CursorHelper.withPointer` (desktop).

---

### New Widget: PlatformCard (`lib/src/widgets/platform_card.dart`)
- **Slice 110:** Create `PlatformCard`: uses `HoverCard` on desktop, `AnimatableCard` on mobile.

---

### New Widget: Cursor Helper
- **Slice 111:** `lib/src/utils/cursor_helper.dart` — `CursorHelper.withPointer` wraps with `MouseRegion` + `SystemMouseCursors.click` on desktop.

---

### New Widget: Haptic Helper
- **Slice 112:** `lib/src/utils/haptic_helper.dart` — `HapticHelper.lightImpact()`, `HapticHelper.selectionClick()`. Mobile only.

---

### New Widget: Keyboard Actions
- **Slice 113:** `lib/src/widgets/keyboard_actions.dart` — `OnboardingKeyboardActions` with Enter (next) and Escape (back) `Shortcuts`/`Actions`.
- **Slice 114:** Add `FocusTraversalGroup` wrapper for desktop Tab order in all onboarding forms.

---

### New Widget: Success Animation
- **Slice 115:** `lib/src/widgets/success_animation.dart` — `SuccessAnimation` using `TweenAnimationBuilder` for animated checkmark.

---

## PHASE 9: Routing & Navigation (Slices 116–125)

**Goal:** Platform-aware transitions, web history, deep linking.

---

### Route Factory
- **Slice 116:** `lib/src/core/platform_page_route.dart` — `createPlatformPageRoute` factory: slide on Android, scale on Windows, fade on Web.
- **Slice 117:** Replace all `MaterialPageRoute` in onboarding + auth pages with `createPlatformPageRoute`.

---

### Web Routing
- **Slice 118:** `lib/src/core/web_router_helper.dart` (conditional import) — `getQueryParam` / `setQueryParam` for deep-linking onboarding state in URL.
- **Slice 119:** `lib/src/core/template_app.dart` — `PopScope` callback for web browser back button during onboarding.

---

### Auth Pages Web Meta
- **Slice 120:** Update browser tab title via `WebMetaTags` on each auth/onboarding step.
- **Slice 121:** Update `<meta name="theme-color">` dynamically to match app primary color.

---

### Route Registration
- **Slice 122:** Add `/onboarding-complete` route to `template_app.dart`.
- **Slice 123:** Ensure `/tenant/select-plan` route still functional after Riverpod migration.

---

## PHASE 10: Theme & Visual Polish (Slices 126–135)

**Goal:** Consistent branding, illustrations, loading states.

---

### Theme
- **Slice 126:** `lib/src/core/theme_controller.dart` — `themeControllerProvider` returns `ThemeData` based on `onboardingState` language. Urdu → `NotoNastaliqUrdu` font.
- **Slice 127:** Audit all onboarding pages for `Theme.of(context).primaryColor` vs `AppColors.primary`. Standardize to `AppColors.primary`.
- **Slice 128:** Add logo/branding asset placeholders to all onboarding pages (replace raw `Icons.store`).

---

### Illustrations
- **Slice 129:** `lib/src/assets/onboarding_illustrations.dart` — `OnboardingIllustrations.getIcon(step)` for step-specific icons.
- **Slice 130:** Add illustrations to: `OnboardingLanguagePage` (done), `OnboardingAccountPage` (done), `BusinessTypePage` (desktop side-by-side), `OperatorSelectionPage` (desktop side-by-side), `VerificationPromptPage`, `ContinueOnboardingPage`.

---

### Loading States
- **Slice 131:** Polish `AuthGate` loading: branded loader with app name + animated logo.
- **Slice 132:** Replace remaining `CircularProgressIndicator` in `VerificationPromptPage` and `ContinueOnboardingPage` with inline `LinearProgressIndicator` or `ShimmerLoading`.
- **Slice 133:** `ShimmerLoading` used in `BusinessTypePage` during module data load.

---

### Step Indicator
- **Slice 134:** `lib/src/core/onboarding_step_switcher.dart` — `OnboardingStepSwitcher` wraps page changes in `AnimatedSwitcher` (fade + scale).
- **Slice 135:** Apply `OnboardingStepSwitcher` to all onboarding page transitions in `template_app.dart`.

---

## PHASE 11: Form Enhancements & Accessibility (Slices 136–145)

**Goal:** Better inputs, validation UX, accessibility.

---

### Form Validation
- **Slice 136:** Add auto-validation on field change (`onChanged` triggers `validate`).
- **Slice 137:** `nextStep()` validates required fields for current step before advancing. Returns false if invalid.
- **Slice 138:** Add phone number auto-formatting: `+92 300 8932525` pattern as user types.
- **Slice 139:** `lib/src/widgets/country_code_picker.dart` — Simple country code dropdown (Pakistan-first `+92`).

---

### Terms & Links
- **Slice 140:** Make Terms & Conditions URL configurable via `PostoOnboardingTemplate` constructor parameter.
- **Slice 141:** "Terms & Conditions" text opens URL in platform-appropriate way (WebView mobile, browser desktop).

---

### Accessibility
- **Slice 142:** Add `Semantics(label: ..., button: true)` to all `GestureDetector`, `InkWell`, `CustomButton` in onboarding pages.
- **Slice 143:** Add `FocusTraversalGroup` to all onboarding forms (desktop Tab order).
- **Slice 144:** Verify all touch targets ≥ 48×48dp on mobile.

---

### Security Hardening
- **Slice 145:** `OnboardingState.reset()` explicitly clears password field. Verify no residual password in memory after signup completion or logout.

---

## PHASE 12: Platform-Specific Details (Slices 146–150)

**Goal:** Final platform polish items.

---

### Android
- **Slice 146:** Add `AdaptiveIcon` usage for module icons on Android 13+ (in `BusinessTypePage` module cards).
- **Slice 147:** Add `MediaQuery.viewInsetsOf` keyboard-aware layout to `ResponsiveContainer` (adjust padding when keyboard open).

---

### Windows
- **Slice 148:** `LayoutBuilder`-based reactive width in `ResponsiveMetrics` for window resize detection.
- **Slice 149:** Apply side-by-side layout to `BusinessTypePage` and `OperatorSelectionPage` on desktop (if not done in earlier slices).

---

### Web
- **Slice 150:** Document `flutter_secure_storage` web `locksmith` service worker setup requirement in README.

---

## PHASE 13: Testing, Cleanup & Documentation (Slices 151–152)

**Goal:** Final verification and docs.

---

### Testing
- **Slice 151:** Write core widget tests: `PlatformDetector`, `ResponsiveMetrics`, `OnboardingNotifier`, `AdaptiveAppBar`, `ResponsiveContainer` at different widths, Tab traversal accessibility.

---

### Final Verification
- **Slice 152:** Run `flutter analyze` + `dart format .`. Build and run on Android, Windows, Web. Verify: layout adapts, haptics work, hover works, URL routing works, full signup → dashboard flow works. Update `MANUAL_TEST_GUIDE.md`.

---

## EXECUTION ORDER SUMMARY

| Phase | Slices | Focus |
|-------|--------|-------|
| 1 — Foundation | 1–20 | Platform detection, state, storage, widgets |
| 2 — AuthGate & Language | 22–35 | Unified language, auth routing, back button |
| 3 — Signup | 34–50 | Riverpod form, secure draft, responsive |
| 4 — Business Type | 48–60 | Adaptive grid, platform cards, side-by-side |
| 5 — Operator & Completion | 58–70 | Responsive operators, success page, callback |
| 6 — Auth Pages | 73–88 | Login, reset, verify, org select — all responsive |
| 7 — Edge Pages | 89–100 | Email confirmed, empty dashboard, suspended tenant, PWA |
| 8 — Shared Widgets | 101–115 | Text fields, buttons, cards, animations, haptics |
| 9 — Routing | 116–125 | Platform transitions, web history, deep linking |
| 10 — Theme & Polish | 126–135 | Illustrations, loading states, branding |
| 11 — Forms & Accessibility | 136–145 | Validation, keyboard, accessibility |
| 12 — Platform Details | 146–150 | Android/Win/Web final polish |
| 13 — Testing & Docs | 151–152 | Tests, lint, manual test guide |

**Total: 152 slices across 13 page-wise sections.**

(End of file - total 462 lines)