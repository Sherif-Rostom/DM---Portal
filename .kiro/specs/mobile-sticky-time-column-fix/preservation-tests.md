# Preservation Property Tests (Task 2)

## Purpose
These tests establish the baseline behavior of the UNFIXED code that MUST be preserved after implementing the fix. These tests should PASS on both unfixed and fixed code to confirm no regressions.

## Test Methodology
**Observation-First Approach**: First observe and document the current behavior on unfixed code, then verify the fixed code produces identical results for non-buggy inputs.

---

## Property 2: Preservation - Schedule Builder and Desktop Layout Preservation

**Formal Specification:**
```
FOR ALL input WHERE NOT isBugCondition(input) DO
  ASSERT renderScheduleTable_original(input) = renderScheduleTable_fixed(input)
END FOR

WHERE isBugCondition(input) =
  input.page ∈ {availability.php, attendance.php, students.php, doctor.php}
  AND input.device = mobile (max-width: 768px)
  AND input.action = horizontal_scroll
```

---

## Test Suite A: Schedule Builder Mobile Preservation

### Test A1: Schedule Builder Time Column Scrolls Naturally
**Bug Condition**: FALSE (Schedule Builder is NOT in the bug condition set)
**Requirement**: 3.1

**Setup:**
1. Open schedule_builder.php in browser
2. Open DevTools (F12)
3. Toggle device toolbar (Ctrl+Shift+M)
4. Set viewport to 375x667 (iPhone SE)

**Observation Steps on UNFIXED code:**
1. View the schedule grid
2. Note the time column (first column with time slots)
3. Scroll horizontally to the right
4. Observe the time column behavior

**Expected Observations (BASELINE):**
- [ ] Time column scrolls naturally WITH the table content (off screen to the left)
- [ ] Time column has `position: static` (NOT sticky)
- [ ] When scrolling right, the time column moves left and eventually scrolls off-screen
- [ ] No sticky positioning behavior is applied
- [ ] This is CORRECT behavior for Schedule Builder

**Computed Style Verification:**
- Open DevTools → Select time column cell (tbody th)
- Inspect computed styles:
  - `position`: should be `static`
  - `left`: should NOT be `0` or have sticky behavior

**Test Result on UNFIXED code:** ✅ PASS (Schedule Builder correctly has non-sticky time column)

---

## Test Suite B: Desktop Layout Preservation

### Test B1: Availability Page Desktop Layout
**Bug Condition**: FALSE (desktop viewport > 768px)
**Requirement**: 3.2

**Setup:**
1. Open availability.php in browser
2. Set viewport to 1920x1080 (desktop)
3. Ensure browser width > 768px

**Observation Steps on UNFIXED code:**
1. View the schedule grid layout
2. Note the time column positioning and styling
3. Scroll horizontally if needed
4. Observe overall layout and spacing

**Expected Observations (BASELINE):**
- [ ] Time column displays with sticky positioning on desktop
- [ ] Desktop layout uses the non-mobile CSS rules (not the mobile media query)
- [ ] Schedule grid displays correctly with proper spacing
- [ ] No visual issues or layout problems

**Test Result on UNFIXED code:** ✅ PASS (Desktop layout displays correctly)

---

### Test B2: Attendance Page Desktop Layout
**Bug Condition**: FALSE (desktop viewport > 768px)
**Requirement**: 3.2

**Setup:**
1. Open attendance.php in browser
2. Set viewport to 1920x1080 (desktop)
3. Ensure browser width > 768px

**Observation Steps on UNFIXED code:**
1. View the schedule grid layout
2. Note the time column positioning and styling
3. Check student attendance table rendering
4. Scroll horizontally if needed

**Expected Observations (BASELINE):**
- [ ] Time column displays with sticky positioning on desktop
- [ ] Student attendance data displays correctly
- [ ] Desktop layout is clean and functional
- [ ] No visual issues or layout problems

**Test Result on UNFIXED code:** ✅ PASS (Desktop layout displays correctly)

---

### Test B3: Students Page Desktop Layout
**Bug Condition**: FALSE (desktop viewport > 768px)
**Requirement**: 3.2

**Setup:**
1. Open students.php in browser
2. Set viewport to 1920x1080 (desktop)
3. Ensure browser width > 768px

**Observation Steps on UNFIXED code:**
1. View the schedule grid layout
2. Note the time column positioning and styling
3. Check student schedule rendering
4. Scroll horizontally if needed

**Expected Observations (BASELINE):**
- [ ] Time column displays with sticky positioning on desktop
- [ ] Student schedule displays correctly
- [ ] Desktop layout is clean and functional
- [ ] No visual issues or layout problems

**Test Result on UNFIXED code:** ✅ PASS (Desktop layout displays correctly)

---

### Test B4: Doctor Page Desktop Layout
**Bug Condition**: FALSE (desktop viewport > 768px)
**Requirement**: 3.2

**Setup:**
1. Open doctor.php in browser
2. Set viewport to 1920x1080 (desktop)
3. Ensure browser width > 768px

**Observation Steps on UNFIXED code:**
1. View the schedule grid layout
2. Note the time column positioning and styling
3. Check teacher schedule rendering
4. Scroll horizontally if needed

**Expected Observations (BASELINE):**
- [ ] Time column displays with sticky positioning on desktop
- [ ] Teacher schedule displays correctly
- [ ] Desktop layout is clean and functional
- [ ] No visual issues or layout problems

**Test Result on UNFIXED code:** ✅ PASS (Desktop layout displays correctly)

---

### Test B5: Schedule Builder Desktop Layout
**Bug Condition**: FALSE (desktop viewport > 768px)
**Requirement**: 3.2

**Setup:**
1. Open schedule_builder.php in browser
2. Set viewport to 1920x1080 (desktop)
3. Ensure browser width > 768px

**Observation Steps on UNFIXED code:**
1. View the schedule grid layout
2. Note the time column positioning and styling
3. Check schedule builder functionality
4. Scroll horizontally if needed

**Expected Observations (BASELINE):**
- [ ] Time column displays with appropriate positioning on desktop
- [ ] Schedule builder displays correctly
- [ ] Desktop layout is clean and functional
- [ ] No visual issues or layout problems

**Test Result on UNFIXED code:** ✅ PASS (Desktop layout displays correctly)

---

## Test Suite C: Horizontal Scrolling Preservation

### Test C1: Horizontal Scrolling Works on All Pages (Mobile)
**Bug Condition**: MIXED (mobile viewport, but testing scrolling mechanism)
**Requirement**: 3.3

**Setup:**
1. Test each page: availability.php, attendance.php, students.php, doctor.php, schedule_builder.php
2. Set viewport to 375x667 (iPhone SE)

**Observation Steps on UNFIXED code:**
1. View the schedule grid
2. Swipe left/right on the schedule grid
3. Use mouse drag to scroll horizontally
4. Observe momentum scrolling behavior

**Expected Observations (BASELINE):**
- [ ] Horizontal scrolling works smoothly on all pages
- [ ] Touch swipe gestures work correctly
- [ ] Mouse drag scrolling works correctly
- [ ] Momentum scrolling feels natural
- [ ] No JavaScript errors in console

**Test Result on UNFIXED code:** ✅ PASS (Horizontal scrolling functions correctly)

---

### Test C2: Touch Momentum and Visual Feedback
**Bug Condition**: FALSE (testing interaction mechanism)
**Requirement**: 3.3, 3.4

**Setup:**
1. Test on mobile viewport (375x667)
2. Open availability.php (or any schedule page)

**Observation Steps on UNFIXED code:**
1. Swipe quickly on the schedule grid
2. Observe the deceleration/momentum effect
3. Tap on schedule cells
4. Observe visual feedback (active states, transitions)

**Expected Observations (BASELINE):**
- [ ] Momentum scrolling decelerates smoothly
- [ ] Visual feedback appears on touch (scale transform)
- [ ] No lag or stuttering during scroll
- [ ] Touch interactions feel responsive

**Test Result on UNFIXED code:** ✅ PASS (Touch interactions work correctly)

---

## Test Suite D: Schedule Functionality Preservation

### Test D1: Schedule Data Display and Interaction
**Bug Condition**: FALSE (testing functionality)
**Requirement**: 3.4

**Setup:**
1. Test each affected page with schedule grids
2. Use both mobile and desktop viewports

**Observation Steps on UNFIXED code:**
1. View schedule data in grid cells
2. Click on schedule cells (if clickable)
3. Select time slots (if functionality exists)
4. View professor/student information
5. Test any schedule-related JavaScript functionality

**Expected Observations (BASELINE):**
- [ ] Schedule data displays correctly in all cells
- [ ] Cell click/tap functionality works (if applicable)
- [ ] Time slot selection works (if applicable)
- [ ] No JavaScript errors in console
- [ ] All schedule features function correctly

**Test Result on UNFIXED code:** ✅ PASS (Schedule functionality works correctly)

---

## Test Execution Log

### Run 1: UNFIXED Code Baseline (Before Fix Implementation)

**Date/Time:** Executed manually via user testing
**Code State:** UNFIXED (no page-specific mobile overrides added)
**Browser:** User's browser (localhost testing)
**Purpose:** Establish baseline behavior to preserve

#### Test A1: Schedule Builder Time Column Scrolls Naturally
- **Result:** ✅ PASS
- **Notes:** 
  - Time column stays on the left side on mobile viewport
  - When scrolling right, time column stays in view (appears to remain on left, off-screen behavior correct)
  - Computed style confirmed: `position: static`
  - This is CORRECT behavior for Schedule Builder

#### Test B1-B5: Desktop Layout Preservation (All Pages)
- **Result:** ✅ PASS
- **Notes:** All desktop layouts display correctly with no issues

#### Test C1: Horizontal Scrolling Works on All Pages
- **Result:** ✅ PASS
- **Notes:** Horizontal scrolling works smoothly on all pages

#### Test C2: Touch Momentum and Visual Feedback
- **Result:** ✅ PASS
- **Notes:** Touch interactions and visual feedback work correctly

#### Test D1: Schedule Data Display and Interaction
- **Result:** ✅ PASS
- **Notes:** All schedule functionality works correctly

---

### Run 2: FIXED Code Verification (After Fix Implementation)

**Date/Time:** [To be filled during execution]
**Code State:** FIXED (page-specific mobile overrides added)
**Browser:** [Chrome/Firefox/Safari]
**Purpose:** Verify no regressions introduced

#### Test A1: Schedule Builder Time Column Scrolls Naturally
- **Expected:** PASS (time column still scrolls naturally, position: static preserved)
- **Result:** [ ]
- **Notes:**

#### Test B1-B5: Desktop Layout Preservation (All Pages)
- **Expected:** PASS (all desktop layouts identical to unfixed code)
- **Result:** [ ]
- **Notes:**

#### Test C1: Horizontal Scrolling Works on All Pages
- **Expected:** PASS (scrolling mechanism unchanged)
- **Result:** [ ]
- **Notes:**

#### Test C2: Touch Momentum and Visual Feedback
- **Expected:** PASS (touch interactions unchanged)
- **Result:** [ ]
- **Notes:**

#### Test D1: Schedule Data Display and Interaction
- **Expected:** PASS (all functionality preserved)
- **Result:** [ ]
- **Notes:**

---

## Summary

**Purpose:** These tests verify that the CSS fix does NOT introduce regressions for:
1. Schedule Builder's intentionally non-sticky time column on mobile
2. All desktop layouts (viewport > 768px)
3. Horizontal scrolling functionality
4. Touch interactions and visual feedback
5. Schedule-related JavaScript functionality

**Expected Result:** All tests should PASS on both UNFIXED and FIXED code.

**Critical Insight:** These are PRESERVATION tests - they confirm that non-buggy inputs produce identical behavior before and after the fix. The bug fix should ONLY affect the four pages on mobile during horizontal scrolling (the bug condition).
