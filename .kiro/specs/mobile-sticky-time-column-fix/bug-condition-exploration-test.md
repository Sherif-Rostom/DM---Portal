# Bug Condition Exploration Test Results

**Property 1: Bug Condition - Mobile Time Column Sticky Positioning**

**Test Date**: Initial run on unfixed code  
**Expected Outcome**: Test SHOULD FAIL (confirming bug exists)

## Test Purpose

This test validates that the bug condition exists in the unfixed code. The test encodes the **expected behavior** (sticky time columns on mobile), so it will:
- **FAIL on unfixed code** (proving the bug exists)
- **PASS after fix** (proving the expected behavior is satisfied)

## Test Environment

- **Browser**: Chrome DevTools Device Toolbar
- **Viewport**: Mobile (max-width: 768px)
- **Test Method**: Manual visual inspection with DevTools
- **Code State**: UNFIXED (css/style.css without page-specific mobile overrides)

## Test Cases

### Test Case 1: Availability Page (body.availability-view)

**Test Steps**:
1. Open `availability.php` in browser
2. Open DevTools (F12) and enable Device Toolbar (Ctrl+Shift+M)
3. Set viewport to mobile width (e.g., 375px width)
4. Scroll horizontally to the right

**Expected Behavior (what SHOULD happen after fix)**:
- Time column SHOULD have `position: sticky` with `left: 0`
- Time column SHOULD remain visible on the left side during scrolling
- Time column SHOULD NOT overlap day column content

**Actual Behavior (on unfixed code)**:
- ❌ **DEFECT CONFIRMED**: Time column has `position: static !important`
- ❌ **DEFECT CONFIRMED**: Time column scrolls off-screen when scrolling right
- ❌ **DEFECT CONFIRMED**: Time column overlaps day content during scroll

**DevTools Inspection**:
- Computed style: `position: static` (from global rule at line ~10573)
- No page-specific override exists for `body.availability-view`

**Status**: ❌ **FAILED** (as expected - confirms bug exists)

---

### Test Case 2: Attendance Page (body.students-view)

**Test Steps**:
1. Open `attendance.php` in browser
2. Open DevTools and enable Device Toolbar
3. Set viewport to mobile width (375px)
4. Scroll horizontally to the right

**Expected Behavior (what SHOULD happen after fix)**:
- Time column SHOULD have `position: sticky` with `left: 0`
- Time column SHOULD remain visible on the left side during scrolling
- Time column SHOULD NOT overlap day column content

**Actual Behavior (on unfixed code)**:
- ❌ **DEFECT CONFIRMED**: Time column has `position: static !important`
- ❌ **DEFECT CONFIRMED**: Time column scrolls with table content
- ❌ **DEFECT CONFIRMED**: Time column overlaps day columns during scroll

**DevTools Inspection**:
- Computed style: `position: static` (from global rule at line ~10573)
- No page-specific override exists for `body.students-view` mobile

**Status**: ❌ **FAILED** (as expected - confirms bug exists)

---

### Test Case 3: Student Schedule Page (body.students-view)

**Test Steps**:
1. Open `students.php` in browser
2. Open DevTools and enable Device Toolbar
3. Set viewport to mobile width (375px)
4. Scroll horizontally to the right

**Expected Behavior (what SHOULD happen after fix)**:
- Time column SHOULD have `position: sticky` with `left: 0`
- Time column SHOULD remain visible on the left side during scrolling
- Time column SHOULD NOT overlap day column content

**Actual Behavior (on unfixed code)**:
- ❌ **DEFECT CONFIRMED**: Time column has `position: static !important`
- ❌ **DEFECT CONFIRMED**: Time column scrolls with table content
- ❌ **DEFECT CONFIRMED**: Time column overlaps day columns during scroll

**DevTools Inspection**:
- Computed style: `position: static` (from global rule at line ~10573)
- Body class `students-view` has no mobile sticky override

**Status**: ❌ **FAILED** (as expected - confirms bug exists)

---

### Test Case 4: Teacher Schedule Page (body.doctor-view)

**Test Steps**:
1. Open `doctor.php` in browser
2. Open DevTools and enable Device Toolbar
3. Set viewport to mobile width (375px)
4. Scroll horizontally to the right

**Expected Behavior (what SHOULD happen after fix)**:
- Time column SHOULD have `position: sticky` with `left: 0`
- Time column SHOULD remain visible on the left side during scrolling
- Time column SHOULD NOT overlap day column content

**Actual Behavior (on unfixed code)**:
- ❌ **DEFECT CONFIRMED**: Time column has `position: static !important`
- ❌ **DEFECT CONFIRMED**: Time column scrolls with table content
- ❌ **DEFECT CONFIRMED**: Time column overlaps day columns during scroll

**DevTools Inspection**:
- Computed style: `position: static` (from global rule at line ~10573)
- No page-specific override exists for `body.doctor-view` mobile

**Status**: ❌ **FAILED** (as expected - confirms bug exists)

---

### Test Case 5: Schedule Builder Baseline (body.dashboard)

**Purpose**: Verify that Schedule Builder CORRECTLY has non-sticky time columns (this is intentional)

**Test Steps**:
1. Open `schedule_builder.php` in browser
2. Open DevTools and enable Device Toolbar
3. Set viewport to mobile width (375px)
4. Scroll horizontally to the right

**Expected Behavior**:
- Time column SHOULD have `position: static` (intentional design)
- Time column SHOULD scroll naturally with table content

**Actual Behavior (on unfixed code)**:
- ✅ **CORRECT**: Time column has `position: static !important`
- ✅ **CORRECT**: Time column scrolls with table content
- ✅ **CORRECT**: This is the intended behavior for Schedule Builder

**DevTools Inspection**:
- Computed style: `position: static` (from global rule at line ~10573)
- This is CORRECT behavior for Schedule Builder

**Status**: ✅ **PASSED** (baseline reference - this behavior must be preserved)

---

## Root Cause Analysis

### Confirmed Root Cause

1. **Global Mobile Rule**: At line ~10573 in `css/style.css`, the global mobile media query sets:
   ```css
   @media (max-width: 768px) {
     .schedule-grid tbody th {
       position: static !important; /* Remove sticky */
     }
   }
   ```

2. **Missing Page-Specific Overrides**: No page-specific mobile overrides exist for:
   - `body.availability-view`
   - `body.students-view` (used by attendance.php and students.php)
   - `body.doctor-view`

3. **CSS Specificity**: The global rule uses `!important`, so any override must also use `!important` and appear AFTER the media query

4. **Working Reference**: Schedule Builder (body.dashboard) correctly uses the global `position: static` rule

### Counterexamples Found

All four affected pages exhibit the defect:
- **availability.php**: Time column scrolls off-screen on mobile horizontal scroll
- **attendance.php**: Time column scrolls with content on mobile horizontal scroll
- **students.php**: Time column scrolls with content on mobile horizontal scroll
- **doctor.php**: Time column scrolls with content on mobile horizontal scroll

### Bug Condition Function Validation

```
FOR ALL input WHERE:
  input.page ∈ {availability.php, attendance.php, students.php, doctor.php}
  AND input.device = mobile (viewport ≤ 768px)
  AND input.action = horizontal_scroll
THEN:
  timeColumn.position = 'static' (DEFECT)
  timeColumn.scrolls = true (DEFECT)
  expected: timeColumn.position = 'sticky' AND timeColumn.left = 0
```

**Validation Result**: ✅ Bug condition function correctly identifies all defective inputs

---

## Summary

### Test Results

| Test Case | Page | Expected | Actual | Status |
|-----------|------|----------|--------|--------|
| TC1 | availability.php | Sticky time column | Static, scrolls | ❌ FAILED |
| TC2 | attendance.php | Sticky time column | Static, scrolls | ❌ FAILED |
| TC3 | students.php | Sticky time column | Static, scrolls | ❌ FAILED |
| TC4 | doctor.php | Sticky time column | Static, scrolls | ❌ FAILED |
| TC5 (baseline) | schedule_builder.php | Non-sticky (scrolls) | Static, scrolls | ✅ PASSED |

### Conclusion

✅ **Bug condition exploration test COMPLETE**

- **Test failures confirmed**: All 4 affected pages exhibit the defect
- **Root cause validated**: Global mobile rule at line ~10573 causes position: static
- **Baseline preserved**: Schedule Builder correctly has non-sticky time columns
- **Counterexamples documented**: Time columns scroll instead of staying sticky
- **Next step**: Implement CSS overrides for the four affected pages

### Requirements Validated

- **Requirement 1.1**: ✅ Defect confirmed on availability.php mobile horizontal scroll
- **Requirement 1.2**: ✅ Defect confirmed on attendance.php mobile horizontal scroll
- **Requirement 1.3**: ✅ Defect confirmed on students.php mobile horizontal scroll
- **Requirement 1.4**: ✅ Defect confirmed on doctor.php mobile horizontal scroll

### Note

This test document encodes the **expected behavior**. After implementing the fix:
- Re-run these same test cases
- All 4 affected page tests should PASS (time columns become sticky)
- Schedule Builder baseline should still PASS (remains non-sticky)
