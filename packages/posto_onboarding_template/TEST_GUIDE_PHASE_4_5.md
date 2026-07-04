# Manual Test Guide — Phase 4 & Phase 5 (Polish Plan)

## Prerequisites
- Run the app on **Android**, **iOS**, **Windows Desktop**, or **Web** (Chrome/Edge)
- Complete onboarding up to the **Business Type** screen (Steps 1–3: Language → Account Details → Business Type)
- You can also start directly by navigating to `/signup` and completing the first two steps

---

## Phase 4 — Business Type

### Test 4.1: Adaptive Grid Layout
| Platform | Expected Behavior |
|----------|-------------------|
| Mobile (Android/iOS) | Cards stack in a single column |
| Desktop/Web | Cards arrange in a responsive multi-column grid |

**Steps:**
1. Navigate to the **Business Type** screen
2. Observe the module cards layout
3. On desktop, resize the browser window narrow → grid collapses to fewer columns
4. On mobile, rotate the device → grid remains single-column

### Test 4.2: Platform Card Selection
| Test | Steps | Expected |
|------|-------|----------|
| Select a card | Tap any module card | Card highlights with primary color border + checkmark |
| Deselect | Tap a different card | Previously selected card returns to neutral; new card highlights |
| Haptic feedback | Tap a card on mobile | Short selection vibration (HapticHelper.selectionClick) |
| Hover on desktop | Mouse-hover a card on Windows/Web | Card lifts slightly via HoverCard |

### Test 4.3: Side-by-Side Illustration (Desktop/Web only)
| Test | Steps | Expected |
|------|-------|----------|
| Side-by-side layout | On Windows/Web, observe the screen | Left panel shows large store icon + "Select Module" title; right panel shows the card grid + CTA button |
| Mobile stacked | On mobile, observe the screen | Icon and text appear **above** the grid, stacked vertically |

### Test 4.4: Continue Button
| Test | Steps | Expected |
|------|-------|----------|
| No selection | Leave all cards unselected → tap **Continue** | Nothing happens (button is blocked) |
| Valid selection | Select any card → tap **Continue** | Navigates to Operator Selection screen; step indicator advances |

---

## Phase 5 — Operator & Completion

### Test 5.1: Operator Selection Page Layout
| Platform | Expected Behavior |
|----------|-------------------|
| Mobile (Android/iOS) | Illustration (icon + text) stacks above the operator cards vertically |
| Desktop/Web | Left panel shows illustration; right panel shows cards + CTA |

**Steps:**
1. From Business Type → tap **Continue**
2. Observe the screen layout
3. On desktop: confirm two-column split (illustration left, form right)
4. On mobile: confirm single column stack

### Test 5.2: Solo / Multi-Operator Selection
| Test | Steps | Expected |
|------|-------|----------|
| Select Solo | Tap **Solo Operator** card | Card highlights; checkmark appears; haptic feedback fires |
| Select Multi | Tap **Multi-Operator** card | Solo card deselects; Multi card highlights |
| Selection persists | Navigate away and return (if draft restored) | Selection restores from SecureDraftStorage |

### Test 5.3: isSoloOperator Persistence (State)
| Test | Steps | Expected |
|------|-------|----------|
| Select Multi-Operator → Continue | Tap Multi card, then **Continue** | Notifier state `isSoloOperator` = `false` |
| Select Solo → Continue | Tap Solo card, then **Continue** | Notifier state `isSoloOperator` = `true` |

**How to verify:**
- Add a temporary debug print after `_handleContinue`:
  ```dart
  debugPrint('isSoloOperator: ${OnboardingNotifier.instance.state.isSoloOperator}');
  ```
- Confirm the printed value matches your selection

### Test 5.4: Organization Creation
| Test | Steps | Expected |
|------|-------|----------|
| Continue with valid data | Fill operator selection → tap **Continue** | Loading spinner appears on CTA; organization is created in Supabase |
| Success snackbar | After creation | Green snackbar: "Welcome to {orgName}! Your workspace is ready." |
| Draft cleared | After success | SecureDraftStorage is cleared (re-opening app starts fresh) |
| Error handling | Disconnect network → tap **Continue** | Red snackbar with error message; redirected to `/login` after 1.5s |

### Test 5.5: Success Page (OnboardingCompletePage)
| Test | Steps | Expected |
|------|-------|----------|
| Success animation | After org creation completes | Green checkmark circle scales in over 600ms |
| Welcome message | After animation | Shows: `Welcome to Posto POS!` + `"Your workspace "{businessType}" is ready."` |
| Auto-navigate | Wait 3 seconds | Navigates to `/dashboard` automatically |
| Web CTA button | On Web only | "Go to Dashboard" button visible at bottom (tap navigates immediately) |

### Test 5.6: `onOnboardingComplete` Callback (Critical)
| Test | Steps | Expected |
|------|-------|----------|
| Callback fires | In your host app, pass `onOnboardingComplete: (result) { debugPrint(result.toString()); }` | Callback is invoked with the `OnboardingResult` before navigating to dashboard |

**How to verify in `template_app.dart` (or wherever PostoOnboardingTemplate is instantiated):**
```dart
PostoOnboardingTemplate(
  modules: [...],
  packs: [...],
  localeState: localeState,
  onOnboardingComplete: (result) {
    debugPrint('✅ Onboarding complete! Type: ${result.businessType}, Multi: ${result.isMultiOperator}');
  },
)
```
- Run the app and complete onboarding
- Check debug console for the ✅ message
- **If you don't see the message, the callback is broken**

### Test 5.7: Back Navigation
| Test | Steps | Expected |
|------|-------|----------|
| Business Type → Operator | From Business Type, tap back arrow | Returns to Business Type (draft still there) |
| Operator → Account | From Operator, tap back arrow | Returns to Account Details |
| Cancel during creation | Disable network, tap Continue, wait for error | App redirects to `/login` |

---

## Summary Checklist

- [ ] **4.1** Grid is responsive (single col mobile, multi col desktop)
- [ ] **4.2** Card selection with haptic + hover works
- [ ] **4.3** Side-by-side layout active on desktop/web
- [ ] **4.4** Continue blocked until selection made
- [ ] **5.1** Operator page uses SideBySideLayout
- [ ] **5.2** Solo/Multi selection toggles correctly with haptic
- [ ] **5.3** `isSoloOperator` saved to notifier state
- [ ] **5.4** Organization creates successfully with snackbar
- [ ] **5.5** Success animation + auto-navigate to dashboard
- [ ] **5.6** 🔴 `onOnboardingComplete` callback fires with correct result
- [ ] **5.7** Back navigation works; error → login redirect

---

**If any test fails**, note the platform (mobile/desktop/web), the exact step, and the observed vs expected behavior so it can be triaged.
