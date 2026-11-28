# QR Attendance Fullscreen Student List Height Bugfix Design

## Overview

This design addresses a timing and DOM manipulation issue in the QR attendance modal's fullscreen mode. When `renderQRStudentList()` replaces the `innerHTML` of `#qrStudentList`, the inline style `max-height:320px` from the initial modal HTML template is reapplied. The existing `reapplyFullscreenStylesIfNeeded()` function attempts to restore fullscreen styles using a 100ms `setTimeout`, but this timing is insufficient—the inline style persists and overrides the fullscreen flex layout.

The fix will modify the inline style in the initial modal HTML template to be conditional or remove it entirely, relying on CSS classes and JavaScript to apply the correct height constraints. Alternatively, the `reapplyFullscreenStylesIfNeeded()` function can be made more aggressive with `!important` overrides or refactored to avoid innerHTML replacement entirely.

## Glossary

- **Bug_Condition (C)**: The condition that triggers the bug - when fullscreen mode is active and the student list innerHTML is replaced during polling refreshes
- **Property (P)**: The desired behavior when the bug condition occurs - student list maintains full flex height without reverting to 320px
- **Preservation**: Existing normal mode (320px max-height) and fullscreen toggle behavior that must remain unchanged
- **renderQRStudentList()**: The function in `js/attendance.js` (line ~456) that rebuilds the student list HTML by replacing `#qrStudentList.innerHTML`
- **reapplyFullscreenStylesIfNeeded()**: The function in `js/attendance.js` (line ~537) that reapplies fullscreen styles with a 100ms setTimeout after DOM updates
- **qrIsFullscreen**: Global boolean variable tracking whether fullscreen mode is currently active
- **#qrStudentList**: The DOM element (div) containing the scrollable list of students who have scanned the QR code
- **Modal HTML Template**: The inline HTML string in `openQRAttendanceModal()` (line ~132) that defines `#qrStudentList` with `style="max-height:320px;..."`

## Bug Details

### Bug Condition

The bug manifests when the QR attendance modal is in fullscreen mode AND the `renderQRStudentList()` function executes during the 3-second polling interval. The function replaces `#qrStudentList.innerHTML`, which causes the browser to reparse and reapply all inline styles from the parent element's definition, including the hardcoded `max-height:320px`.

**Formal Specification:**
```
FUNCTION isBugCondition(state)
  INPUT: state of type { qrIsFullscreen: boolean, renderCalled: boolean }
  OUTPUT: boolean
  
  RETURN state.qrIsFullscreen == true
         AND state.renderCalled == true
         AND document.getElementById('qrStudentList') exists
         AND document.getElementById('qrStudentList').style.maxHeight == "320px"
END FUNCTION
```

### Examples

- **Example 1**: User clicks "Fullscreen" button → list expands correctly → after 3 seconds, polling refresh occurs → `renderQRStudentList()` runs → list reverts to 320px height with scrollbar (BUG)
- **Example 2**: User is in fullscreen mode → student scans QR code → `renderQRStudentList()` runs to add new student → list height collapses to 320px (BUG)
- **Example 3**: User clicks "Show Missing" filter → `renderQRStudentList()` runs while in fullscreen → list height reverts to 320px (BUG)
- **Edge case**: User is NOT in fullscreen mode → polling refresh occurs → list correctly maintains 320px max-height (CORRECT - no bug)

## Expected Behavior

### Preservation Requirements

**Unchanged Behaviors:**
- Normal mode (non-fullscreen) must continue to display `#qrStudentList` with `max-height: 320px` and vertical scrolling
- Fullscreen toggle button must continue to work, switching between normal and fullscreen layouts
- Student list rendering (new students appearing, filter toggling, empty states) must continue to work correctly
- QR code image scaling and modal layout transitions must remain unchanged
- Polling intervals (3s for student list, 15s for QR refresh) must remain unchanged

**Scope:**
All inputs that do NOT involve fullscreen mode being active should be completely unaffected by this fix. This includes:
- Normal mode student list rendering and scrolling
- Modal opening/closing behavior
- QR code generation and display
- Student status updates (present/absent badges, timestamps)
- Filter button functionality in normal mode

## Hypothesized Root Cause

Based on the bug description and code analysis, the most likely issues are:

1. **Inline Style Persistence**: The initial modal HTML template in `openQRAttendanceModal()` (line ~132) defines `#qrStudentList` with inline style `max-height:320px`. When `renderQRStudentList()` replaces `innerHTML`, this inline style remains on the element and takes precedence over JavaScript-applied styles.

2. **Insufficient setTimeout Timing**: The `reapplyFullscreenStylesIfNeeded()` function uses a 100ms setTimeout before calling `applyFullscreenStyles()`. This delay may be too short for the browser to fully parse and apply the inline styles before the override occurs, or too long such that the inline style has already been applied and rendered.

3. **Missing !important on Fullscreen Styles**: While `applyFullscreenStyles()` uses `!important` on some properties (e.g., `flex: 1 1 auto !important`), the `max-height: none !important` may not be properly concatenated with `cssText +=`, causing it to not override the inline `max-height:320px`.

4. **CSS Specificity Issue**: The inline style `max-height:320px` has the highest specificity in CSS, so JavaScript-applied styles without `!important` cannot override it, even when using `.style.maxHeight = "none"`.

## Correctness Properties

Property 1: Bug Condition - Fullscreen List Maintains Flex Height

_For any_ state where fullscreen mode is active (qrIsFullscreen == true) and renderQRStudentList() is called, the fixed code SHALL ensure that #qrStudentList maintains `max-height: none` and `flex: 1 1 auto`, filling all available vertical space without reverting to 320px.

**Validates: Requirements 2.1, 2.2, 2.3**

Property 2: Preservation - Normal Mode Height Constraint

_For any_ state where fullscreen mode is NOT active (qrIsFullscreen == false), the fixed code SHALL produce exactly the same behavior as the original code, maintaining #qrStudentList at `max-height: 320px` with vertical scrolling.

**Validates: Requirements 3.1, 3.2, 3.3, 3.4, 3.5**

## Fix Implementation

### Changes Required

Assuming our root cause analysis is correct, we will implement **Solution A: Remove Inline Style from Template** as the primary approach:

**File**: `js/attendance.js`

**Function**: `openQRAttendanceModal()` (starting around line 80)

**Specific Changes**:

1. **Remove Inline max-height from Modal Template**: 
   - Locate the modal HTML template definition where `#qrStudentList` is created (line ~132)
   - Change: `<div id="qrStudentList" style="max-height:320px; overflow-y:auto; border:1px solid var(--card-border); border-radius:12px; background:var(--surface-2);">`
   - To: `<div id="qrStudentList" class="qr-student-list" style="overflow-y:auto; border:1px solid var(--card-border); border-radius:12px; background:var(--surface-2);">`
   - Add CSS class `qr-student-list` to manage height via CSS instead of inline styles

2. **Add CSS Rule for Normal Mode Height**:
   - In the `<style>` block within `openQRAttendanceModal()` (or in `style.css` if preferred)
   - Add rule: `.qr-student-list { max-height: 320px; }`
   - This provides the default 320px height for normal mode

3. **Enhance applyFullscreenStyles() for Robust Override**:
   - In `applyFullscreenStyles()` function (line ~281), ensure fullscreen styling uses proper !important
   - Current code (line ~317): `studentList.style.cssText += "; max-height: none !important; flex: 1 1 auto !important; min-height: 0 !important; height: auto !important; overflow-y: auto !important;";`
   - Verify this line is correctly applying styles with !important flags
   - Optionally, change to direct property assignment for clarity:
     ```javascript
     studentList.style.setProperty('max-height', 'none', 'important');
     studentList.style.setProperty('flex', '1 1 auto', 'important');
     studentList.style.setProperty('min-height', '0', 'important');
     studentList.style.setProperty('height', 'auto', 'important');
     ```

4. **Reduce setTimeout Delay or Remove It**:
   - In `reapplyFullscreenStylesIfNeeded()` (line ~537), the current implementation uses `setTimeout(() => applyFullscreenStyles(modal, true), 100)`
   - Since we've removed the inline style conflict, we can reduce this delay or remove it entirely
   - Change to: `setTimeout(() => applyFullscreenStyles(modal, true), 0)` (next tick) or call directly without setTimeout

5. **Verify Reset in Normal Mode**:
   - In `applyFullscreenStyles()` when `isFullscreen === false` (line ~380+)
   - Ensure the reset removes all fullscreen overrides: 
     ```javascript
     studentList.style.maxHeight = ""; // This will fall back to CSS class rule (320px)
     studentList.style.flex = "";
     studentList.style.minHeight = "";
     studentList.style.height = "";
     ```

### Alternative Solution B (Fallback)

If Solution A doesn't fully resolve the issue, we can implement a more aggressive approach:

**Approach**: Instead of replacing `innerHTML`, use targeted DOM manipulation to update only the content that changed

**Changes**:
- Refactor `renderQRStudentList()` to compare previous and current student lists
- Only add/remove/update individual student `<div>` elements instead of rebuilding entire innerHTML
- This avoids triggering any style reapplication from the parent element

This is more complex but would eliminate the root cause entirely by avoiding innerHTML replacement.

## Testing Strategy

### Validation Approach

The testing strategy follows a two-phase approach: first, surface counterexamples that demonstrate the bug on unfixed code, then verify the fix works correctly and preserves existing behavior.

### Exploratory Bug Condition Checking

**Goal**: Surface counterexamples that demonstrate the bug BEFORE implementing the fix. Confirm or refute the root cause analysis. If we refute, we will need to re-hypothesize.

**Test Plan**: Write tests that simulate fullscreen mode, trigger `renderQRStudentList()`, and observe whether `#qrStudentList` maintains flex height or reverts to 320px. Run these tests on the UNFIXED code to observe failures and understand the root cause.

**Test Cases**:
1. **Fullscreen Polling Refresh Test**: Enter fullscreen mode, wait for polling refresh (3s), verify list height reverts to 320px (will fail on unfixed code)
2. **Fullscreen Manual Refresh Test**: Enter fullscreen mode, click "Refresh List" button, verify list height collapses to 320px (will fail on unfixed code)
3. **Fullscreen Filter Toggle Test**: Enter fullscreen mode, click "Show Missing" filter, verify list height reverts to 320px (will fail on unfixed code)
4. **Normal Mode Stability Test**: Stay in normal mode, trigger multiple refreshes, verify list maintains 320px correctly (should pass on unfixed code)

**Expected Counterexamples**:
- In fullscreen mode, after any call to `renderQRStudentList()`, the computed style `#qrStudentList.style.maxHeight` returns "320px" instead of "none"
- The visual height of the student list collapses from full container height to 320px with scrollbar appearing
- Possible causes: inline style persistence, insufficient setTimeout delay, CSS specificity conflict

### Fix Checking

**Goal**: Verify that for all inputs where the bug condition holds, the fixed function produces the expected behavior.

**Pseudocode:**
```
FOR ALL state WHERE isBugCondition(state) DO
  renderQRStudentList()
  result := getComputedStyle(document.getElementById('qrStudentList'))
  ASSERT result.maxHeight == "none" OR result.flex == "1 1 auto"
  ASSERT visualHeightFillsContainer(document.getElementById('qrStudentList'))
END FOR
```

**Test Cases**:
1. **Fullscreen Polling Persistence**: Enter fullscreen, wait through 5+ polling cycles (15+ seconds), verify list stays at full height throughout
2. **Fullscreen with New Students**: Enter fullscreen, simulate new students scanning (triggering renderQRStudentList), verify height persists
3. **Fullscreen Filter Toggle Persistence**: Enter fullscreen, toggle "Show Missing" filter multiple times, verify height persists
4. **Fullscreen After Multiple Toggles**: Toggle fullscreen on/off 3 times, verify height is correct in fullscreen after each toggle

### Preservation Checking

**Goal**: Verify that for all inputs where the bug condition does NOT hold, the fixed function produces the same result as the original function.

**Pseudocode:**
```
FOR ALL state WHERE NOT isBugCondition(state) DO
  ASSERT renderQRStudentList_original(state) == renderQRStudentList_fixed(state)
  ASSERT normalModeHeightBehavior_original() == normalModeHeightBehavior_fixed()
END FOR
```

**Testing Approach**: Property-based testing is recommended for preservation checking because:
- It generates many test cases automatically across the input domain
- It catches edge cases that manual unit tests might miss
- It provides strong guarantees that behavior is unchanged for all non-buggy inputs

**Test Plan**: Observe behavior on UNFIXED code first for normal mode interactions, then write property-based tests capturing that behavior.

**Test Cases**:
1. **Normal Mode Height Preservation**: Stay in normal mode throughout entire session, verify list maintains 320px max-height with scrolling
2. **Normal Mode Refresh Preservation**: In normal mode, trigger 10+ polling refreshes, verify height stays at 320px consistently
3. **Normal Mode Filter Preservation**: In normal mode, toggle "Show Missing" filter, verify 320px height maintained
4. **Fullscreen Toggle Preservation**: Toggle fullscreen on/off 5 times, verify normal mode shows 320px every time
5. **Student List Updates Preservation**: Add students (via mock API responses) in both modes, verify styling matches original behavior
6. **Empty State Preservation**: Test empty student list rendering in both modes, verify "No students..." message displays correctly
7. **QR Code Generation Preservation**: Verify QR code generation, refresh interval (15s), and display are unaffected by the fix

### Unit Tests

- Test `applyFullscreenStyles()` with `isFullscreen=true` parameter, verify it sets `max-height: none` with !important
- Test `applyFullscreenStyles()` with `isFullscreen=false` parameter, verify it resets max-height to allow CSS default (320px)
- Test `renderQRStudentList()` in both fullscreen and normal modes, verify correct height after render
- Test edge case: call `renderQRStudentList()` when `#qrStudentList` element doesn't exist (should not throw error)
- Test `reapplyFullscreenStylesIfNeeded()` when `qrIsFullscreen=false`, verify it does nothing
- Test modal HTML template generation, verify `#qrStudentList` has no inline `max-height` style

### Property-Based Tests

- Generate random sequences of user actions (fullscreen toggle, refresh, filter toggle) and verify height correctness after each action
- Generate random student lists (0-100 students) and verify rendering works correctly in both modes with proper heights
- Generate random timing scenarios (immediate refresh vs delayed refresh) and verify fullscreen height persists
- Test across different viewport sizes to ensure fullscreen flex layout adapts correctly

### Integration Tests

- Test full user flow: open modal → enter fullscreen → wait for multiple polling cycles → verify continuous full height
- Test full user flow: open modal → students scan QR codes → enter fullscreen → verify list fills available space
- Test full user flow: open modal → enter fullscreen → click "Show Missing" → click "Show All" → verify height maintained throughout
- Test modal close and reopen while in fullscreen mode, verify fullscreen state resets correctly
- Test multiple modals opened sequentially (close and reopen for different schedule slots), verify no state leakage affects height behavior
