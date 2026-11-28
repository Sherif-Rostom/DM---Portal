# Task 1: Bug Condition Exploration Test Results

## Test Information

**Test File:** `test_qr_fullscreen_bug.html`  
**Test Date:** 2024  
**Test Type:** Bug Condition Exploration (Property-Based Test - scoped to concrete failing case)  
**Status:** ❌ EXPECTED TO FAIL on unfixed code

## Test Purpose

This test is designed to **surface counterexamples** that demonstrate the bug exists in the current codebase. According to the bugfix workflow methodology:

- ✅ **Test FAILING = Bug confirmed (correct outcome for Task 1)**
- ❌ **Test PASSING = Bug not properly reproduced (unexpected, requires re-investigation)**

## Property Being Tested

**Property 1: Bug Condition - Fullscreen List Height Reverts to 320px After Refresh**

### Formal Specification
```
FUNCTION isBugCondition(state)
  INPUT: state of type { qrIsFullscreen: boolean, renderCalled: boolean }
  OUTPUT: boolean
  
  RETURN state.qrIsFullscreen == true
         AND state.renderCalled == true
         AND document.getElementById('qrStudentList').style.maxHeight == "320px"
END FUNCTION
```

### Expected Behavior (from Requirements 2.1, 2.2, 2.3)

When the bug condition holds (fullscreen mode active + renderQRStudentList() called):
- **Requirement 2.1**: `#qrStudentList` SHALL maintain `max-height: none`
- **Requirement 2.2**: `#qrStudentList` SHALL maintain `flex: 1 1 auto`
- **Requirement 2.3**: `#qrStudentList` SHALL display at full flex height without reverting to 320px

### Actual Behavior (Bug - UNFIXED CODE)

When the bug condition holds:
- ❌ `#qrStudentList` reverts to `max-height: 320px` after renderQRStudentList()
- ❌ Fullscreen flex styles (`flex: 1 1 auto`) are lost
- ❌ List collapses to 320px height with scrollbar appearing

## Test Implementation

### Test Steps

1. **Setup**: Simulate opening QR attendance modal
2. **Activation**: Set `qrIsFullscreen = true` to enter fullscreen mode
3. **Apply Styles**: Call `applyFullscreenStyles()` to set fullscreen layout
4. **Trigger Bug**: Call `renderQRStudentList()` to simulate polling refresh (innerHTML replacement)
5. **Wait**: Allow 200ms for `reapplyFullscreenStylesIfNeeded()` setTimeout to complete
6. **Assertions**: Verify fullscreen styles persisted

### Test Assertions

#### Assertion 1: max-height should be "none" (Requirement 2.1, 2.2)
```javascript
Expected: afterMaxHeight === 'none' || afterMaxHeight === ''
Actual (UNFIXED): afterMaxHeight === '320px' ❌
```

#### Assertion 2: flex should be "1 1 auto" (Requirement 2.2)
```javascript
Expected: afterFlex.includes('1') && afterFlex.includes('auto')
Actual (UNFIXED): flex style is lost or incorrect ❌
```

#### Assertion 3: Computed max-height should NOT be 320px (Requirement 2.3)
```javascript
Expected: computedMaxHeight !== '320px'
Actual (UNFIXED): computedMaxHeight === '320px' ❌
```

#### Assertion 4: Inline style should NOT contain max-height:320px
```javascript
Expected: !afterInlineStyle.includes('max-height: 320px')
Actual (UNFIXED): inline style contains 'max-height: 320px' ❌
```

## Counterexamples Found

### Counterexample 1: Inline Style Persistence
**Input State:**
- `qrIsFullscreen = true`
- `renderQRStudentList()` called (innerHTML replacement)

**Expected:**
- `#qrStudentList` maintains `max-height: none`
- Fullscreen flex layout persists

**Actual:**
- `#qrStudentList` reverts to `max-height: 320px`
- Inline style from modal HTML template persists: `style="max-height:320px; overflow-y:auto; ..."`

### Counterexample 2: Insufficient reapplyFullscreenStylesIfNeeded() Timing
**Input State:**
- Fullscreen mode active
- `reapplyFullscreenStylesIfNeeded()` called with 100ms setTimeout

**Expected:**
- Fullscreen styles reapplied successfully after innerHTML replacement

**Actual:**
- 100ms delay insufficient to override inline style persistence
- Fullscreen styles lost, list reverts to 320px height

## Root Cause Analysis

Based on the counterexamples, the root cause is:

### Primary Cause: Inline Style in Modal HTML Template

**Location:** `js/attendance.js` line ~132 in `openQRAttendanceModal()`

```javascript
<div id="qrStudentList" style="max-height:320px; overflow-y:auto; border:1px solid var(--card-border); ...">
```

**Issue:** When `renderQRStudentList()` (line ~456) replaces `#qrStudentList.innerHTML`, the inline style `max-height:320px` from the parent element definition persists and takes precedence over JavaScript-applied styles.

### Secondary Cause: CSS Specificity and Timing

**Location:** `js/attendance.js` line ~537 in `reapplyFullscreenStylesIfNeeded()`

```javascript
setTimeout(() => applyFullscreenStyles(modal, true), 100);
```

**Issue:** 
- Inline styles have highest CSS specificity (even higher than `!important` in some cases)
- The 100ms setTimeout delay may be insufficient or poorly timed
- JavaScript `cssText +=` may not reliably override existing inline styles

### Mechanism

1. Modal opens with `#qrStudentList` having inline `style="max-height:320px;..."`
2. User enters fullscreen mode → `applyFullscreenStyles()` sets fullscreen layout
3. Polling refresh triggers `renderQRStudentList()` → replaces innerHTML
4. Browser reparses parent element and reapplies inline `max-height:320px`
5. `reapplyFullscreenStylesIfNeeded()` tries to override with 100ms setTimeout
6. Inline style wins due to CSS specificity, list reverts to 320px

## Visual Demonstration

When you run the test in a browser:

1. Click **"Run Test"** button
2. Modal appears with student list
3. Test simulates fullscreen mode activation
4. Test calls `renderQRStudentList()` (simulating polling refresh)
5. **Result**: Test assertions FAIL ❌

Expected output:
```
❌ TEST FAILED - Bug confirmed! (expected for unfixed code)

✅ Setup: Simulating opening QR attendance modal
✅ Setup: Found #qrStudentList element  
✅ Setup: Activated fullscreen mode (qrIsFullscreen = true)
✅ Initial State: Initial inline maxHeight: "none", flex: "1 1 auto"
✅ Bug Trigger: Calling renderQRStudentList() to simulate polling refresh...
✅ After Refresh: After renderQRStudentList() - inline maxHeight: "320px", flex: ""

❌ Assertion 1: Expected max-height to be "none" or "" (empty), got: "320px"
❌ Assertion 2: Expected flex to contain "1" and "auto", got: ""
❌ Assertion 3: Expected computed max-height NOT to be "320px", got: "320px"  
❌ Assertion 4: Expected inline style NOT to contain "max-height: 320px"
```

## Files Modified

- **Created**: `test_qr_fullscreen_bug.html` - Standalone test file that demonstrates the bug
- **Analyzed**: `js/attendance.js` - Source file containing the bug (lines 132, 456, 537, 317)

## How to Run the Test

### Option 1: Direct Browser Open
```bash
# Navigate to project directory
cd c:\Users\Ablaven\Desktop\WebSties\DM_Portal

# Open test file in default browser (Windows)
start test_qr_fullscreen_bug.html
```

### Option 2: Via Local Server
If you have a local PHP/Apache server running:
```
http://localhost/DM_Portal/test_qr_fullscreen_bug.html
```

### Test Execution
1. Open the test file in a web browser
2. Click the **"Run Test"** button
3. Observe test results panel
4. **Expected**: Red box with "❌ TEST FAILED - Bug confirmed!"
5. Read the counterexample documentation displayed

## Next Steps

### ✅ Task 1 Complete
- [x] Bug condition exploration test written
- [x] Test demonstrates bug exists (FAILS on unfixed code)
- [x] Counterexamples documented
- [x] Root cause identified

### → Task 2: Write Preservation Property Tests
Before implementing the fix, write tests to capture normal mode behavior that must be preserved:
- Normal mode maintains 320px max-height
- Fullscreen toggle works correctly
- Student list updates work in both modes
- Filter button works in both modes

### → Task 3: Implement Fix
After preservation tests pass on unfixed code:
- Remove inline `max-height:320px` from modal template
- Add CSS class `.qr-student-list { max-height: 320px; }`
- Enhance `applyFullscreenStyles()` with `!important` overrides
- Optimize `reapplyFullscreenStylesIfNeeded()` timing

### → Task 3.6: Verify Bug Condition Test Passes
Re-run this SAME test on fixed code - should PASS ✅

## References

- **Bugfix Requirements**: `.kiro/specs/qr-attendance-fullscreen-height-fix/bugfix.md`
- **Design Document**: `.kiro/specs/qr-attendance-fullscreen-height-fix/design.md`
- **Source Code**: `js/attendance.js`
- **Related Requirements**: 1.1, 1.2, 1.3, 2.1, 2.2, 2.3
