# Manual Test Guide

Use this guide to verify the onboarding template works correctly across platforms.

## Prerequisites

- Flutter SDK 3.7.0 or later
- A Supabase project with the onboarding migration applied
- Supabase URL and anon key configured in `lib/main.dart`

## Build and Run

```bash
flutter pub get
flutter run
```

## Test Matrix

### Android / iOS

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Launch app | Shows language selection (English / Urdu) |
| 2 | Tap English or Urdu | Navigates to login page |
| 3 | Tap "Create account" | Navigates to signup page |
| 4 | Enter org name (min 2 chars) | Availability check triggers after 400ms debounce |
| 5 | Enter full name, phone, email, password | Fields sync to Riverpod state and secure draft storage |
| 6 | Enter mismatched confirm password | Shows inline error below confirm field |
| 7 | Tap terms link | Opens terms URL in in-app browser |
| 8 | Tap "Create Workspace" | Navigates to business type selection |
| 9 | Select a module | Module card shows selected state with check icon |
| 10 | Tap "Continue" | Navigates to operator selection |
| 11 | Select Solo or Multi operator | Selection card highlights |
| 12 | Tap "Continue" | Creates org via RPC, shows success snackbar, navigates to complete page |
| 13 | Wait 3 seconds on complete page | Auto-navigates to dashboard |
| 14 | Pull to refresh / hot reload | Draft data persists across sessions |
| 15 | Navigate back from signup | Clears draft and returns to login |

### Windows Desktop

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Launch app | Side-by-side layout on wide screens (illustration left, form right) |
| 2 | Check StepIndicator | Larger circles (40px), thicker connectors (3px), larger labels (14px) |
| 3 | Hover over module cards | HoverCard elevates with smooth animation |
| 4 | Check AdaptiveAppBar | Taller app bar (72px) with larger title (22px) |
| 5 | Press Enter in form | Triggers submit via keyboard actions |
| 6 | Press Backspace/Escape | Triggers back navigation via keyboard actions |

### Web

| Step | Action | Expected Result |
|------|--------|-----------------|
| 1 | Launch app | Same as desktop, side-by-side layout |
| 2 | Auth redirect | `emailRedirectTo` points to `/email-confirmed` |
| 3 | Confirm email via Supabase email | Redirects to `/email-confirmed` page |
| 4 | Tap "Continue Setup" | Navigates to continue onboarding page |
| 5 | Check URL | Contains auth hash parameters after email confirmation |

### Responsive Breakpoints

| Width | Expected Layout |
|-------|-----------------|
| < 600px | Mobile: single column, stacked layout |
| 600-1023px | Tablet: centered content with 24px horizontal padding |
| >= 1024px | Desktop: side-by-side layout, illustration left |

## Edge Cases

| Scenario | Expected Result |
|----------|-----------------|
| Signup with existing email | Snackbar: "Email already registered" |
| Signup with existing org name | Availability indicator shows red/unavailable |
| Empty form submission | Inline validation errors on all required fields |
| Network error during org creation | Force sign out, error snackbar, redirect to login |
| Draft exists on app start | Continue onboarding page offers resume or start fresh |
| Password toggle (tap) | Shows/hides password |
| Password toggle (long press) | Reveals password for 2 seconds then hides |

## Known Limitations

- `flutter_secure_storage` on web requires the `locksmith` service worker setup (see README)
- `debugDefaultTargetPlatformOverride` is deprecated; desktop platform detection in tests requires platform mocking
