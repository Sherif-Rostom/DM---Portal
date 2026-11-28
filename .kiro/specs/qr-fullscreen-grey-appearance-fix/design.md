# Design Document: QR Attendance Fullscreen Grey Appearance Fix

## Overview

This design document applies the bug condition methodology to fix the visual regression where the QR attendance modal becomes grey and dull when entering fullscreen mode, instead of maintaining the bright, vibrant glassmorphism appearance.

## Bug Condition Specification

### Bug Condition (C(X))

The bug occurs when:

```
isBugCondition(state) = 
  state.modalId === "qrModalCard" AND
  state.isFullscreen === true
```

**Concrete manifestation:**
- The QR attendance modal element with id "qrModalCard" has the class `qr-fullscreen-active`
- The user has clicked the fullscreen toggle button
- The `applyFullscreenStyles(modal, true)` function has been called

### Current Defective Behavior

When `isBugCondition(state)` is true:
- The modal-card element appears grey and dull
- The glassmorphism effect (backdrop-filter with blur, saturation, brightness) is not visible
- The interface appears washed out compared to normal modal mode
- The visual appearance is inconsistent with the schedule builder modal in fullscreen

### Root Cause Analysis

Based on code inspection:

1. **JavaScript applies inline styles** (attendance.js, lines 306-309):
   ```javascript
   modalCard.style.backdropFilter = "blur(48px) saturate(180%) brightness(1.05)";
   modalCard.style.webkitBackdropFilter = "blur(48px) saturate(180%) brightness(1.05)";
   ```

2. **CSS may override with higher specificity**: The style.css file contains multiple rules for `.modal-card` with backdrop-filter, some using `!important`. When the modal enters fullscreen, the CSS rules may be overriding the JavaScript inline styles.

3. **Missing fullscreen-specific CSS rule**: Unlike the schedule builder modal which maintains its appearance, the QR modal lacks explicit CSS rules for `.qr-fullscreen-active .modal-card` to ensure proper glassmorphism in fullscreen mode.

## Expected Behavior Properties

### Property 1: Bug Condition - Fullscreen Glassmorphism (P(result))

When the QR modal is in fullscreen mode (isBugCondition is true), the following property must hold:

```
expectedBehavior(visualState) =
  visualState.backdropFilter === "blur(48px) saturate(180%) brightness(1.05)" AND
  visualState.appearance === "bright and vibrant" AND
  visualState.glassmorphismEffect === "visible" AND
  visualState.consistentWith === "normalModalMode"
```

**Concrete specification:**
- The `.modal-card` element within `#qrModalCard.qr-fullscreen-active` SHALL have:
  - `backdrop-filter: blur(48px) saturate(180%) brightness(1.05) !important`
  - `-webkit-backdrop-filter: blur(48px) saturate(180%) brightness(1.05) !important`
- The background color SHALL remain `var(--card)` with proper semi-transparency
- The border and shadows SHALL match the normal modal appearance
- The visual brightness and saturation SHALL match the schedule builder modal in fullscreen

### Property 2: Fullscreen Layout

When in fullscreen mode, the layout properties shall be:

```
layoutProperty(state) =
  state.modalBody.display === "flex" AND
  state.modalBody.flexDirection === "row" AND
  state.qrSection.flex === "0 0 60%" AND
  state.studentSection.flex === "0 0 40%"
```

## Preservation Requirements

### Preservation 1: Normal Mode Appearance (¬C(X) where X.isFullscreen = false)

**Condition:**
```
isNormalMode(state) = 
  state.modalId === "qrModalCard" AND
  state.isFullscreen === false
```

**Preserved Behavior:**
- The modal-card SHALL continue to display with bright, vibrant glassmorphism
- The backdrop-filter effect SHALL remain as defined in CSS
- The modal layout SHALL remain vertical (QR above student list)
- The transition animations SHALL continue to work smoothly

### Preservation 2: Other Modals (¬C(X) where X.modalId ≠ "qrModalCard")

**Condition:**
```
isOtherModal(state) =
  state.modalId !== "qrModalCard"
```

**Preserved Behavior:**
- The schedule builder modal in fullscreen SHALL continue to display correctly
- Other application modals SHALL continue to render their glassmorphism effects correctly
- Modal backdrop-filter rules SHALL continue to apply as defined in CSS

### Preservation 3: Fullscreen Transitions

**Condition:**
```
isTransitioning(state) =
  state.transitioningBetweenModes === true
```

**Preserved Behavior:**
- Transitions between normal and fullscreen modes SHALL remain smooth
- No visual artifacts SHALL appear during transitions
- The fullscreen toggle button SHALL continue to work correctly
- The exit fullscreen functionality SHALL continue to work correctly

### Preservation 4: Mobile and Responsive Behavior

**Condition:**
```
isMobileOrSmallScreen(state) =
  state.viewport.width < 760
```

**Preserved Behavior:**
- Mobile layouts SHALL continue to work correctly
- Responsive breakpoints SHALL continue to apply as designed
- Touch interactions SHALL continue to work correctly

## Technical Implementation Strategy

### Solution: Add CSS Rule with Higher Specificity

Add a specific CSS rule that targets the fullscreen QR modal with `!important` to ensure the glassmorphism effect is always applied:

```css
/* Ensure QR modal maintains bright glassmorphism in fullscreen mode */
#qrModalCard.qr-fullscreen-active .modal-card {
  backdrop-filter: blur(48px) saturate(180%) brightness(1.05) !important;
  -webkit-backdrop-filter: blur(48px) saturate(180%) brightness(1.05) !important;
}
```

**Why this works:**
1. **High specificity**: The selector `#qrModalCard.qr-fullscreen-active .modal-card` has higher specificity than generic `.modal-card` rules
2. **!important flag**: Ensures this rule overrides any other conflicting rules
3. **Consistent with existing pattern**: Matches how other fullscreen modals (like schedule builder) maintain their appearance
4. **No JavaScript changes needed**: The existing JavaScript correctly adds the `qr-fullscreen-active` class; we just need the CSS to respond correctly

### Location

The CSS rule should be added to: `css/style.css`

**Recommended placement**: After the existing `.modal-card` rules, near line 4343 (after the general modal-card styling), or in the section with other QR-modal specific rules.

## Verification Strategy

### Fix Verification (Bug Condition Test)

**Test Input:** QR modal in fullscreen mode (isBugCondition = true)

**Expected Result:**
1. Modal appears bright and vibrant
2. Glassmorphism effect is clearly visible
3. Appearance matches normal modal mode
4. Appearance matches schedule builder modal in fullscreen

**Verification Method:**
1. Open attendance page
2. Click on a lecture slot to open attendance modal
3. Click "Generate QR" button
4. Click "Fullscreen" button
5. **Observe**: Modal should be bright and vibrant, not grey
6. **Compare**: Visual appearance should match schedule builder modal fullscreen

### Preservation Verification

**Test 1: Normal Mode**
- Open QR modal without fullscreen
- **Expect**: Bright, vibrant appearance (unchanged)

**Test 2: Fullscreen Toggle**
- Toggle between normal and fullscreen multiple times
- **Expect**: Smooth transitions, correct appearance in both modes

**Test 3: Schedule Builder Modal**
- Open schedule builder modal in fullscreen
- **Expect**: Continues to work correctly (unchanged)

**Test 4: Mobile View**
- Test on mobile device or narrow viewport
- **Expect**: Layout continues to work correctly

## Summary

This design applies the bug condition methodology to fix the QR attendance modal fullscreen appearance issue:

- **Bug Condition (C(X))**: QR modal in fullscreen mode
- **Expected Behavior (P)**: Bright, vibrant glassmorphism with proper backdrop-filter
- **Preservation (¬C(X))**: Normal mode, other modals, transitions all remain unchanged
- **Solution**: Add CSS rule with high specificity and !important flag
- **Verification**: Visual inspection and cross-browser testing
