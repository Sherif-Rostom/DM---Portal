# Preservation Test Execution Guide

**Server URL:** http://localhost/
**Code State:** UNFIXED (before implementing CSS overrides)
**Purpose:** Establish baseline behavior that must be preserved

---

## Quick Test Checklist

Before starting, make sure:
- [ ] Local server is running at http://localhost/
- [ ] Browser DevTools is available (F12)
- [ ] You're testing on the UNFIXED code (no CSS overrides added yet)

---

## Test A1: Schedule Builder Mobile - Time Column Scrolls Naturally ✅

**What we're testing:** Schedule Builder should have a time column that scrolls naturally with the table (NOT sticky) on mobile. This is CORRECT behavior that must be preserved.

### Steps:

1. **Open Schedule Builder:**
   - URL: `http://localhost/schedule_builder.php`
   - Login if needed

2. **Switch to Mobile View:**
   - Press `F12` to open DevTools
   - Press `Ctrl+Shift+M` to toggle device toolbar
   - Select "iPhone SE" or set viewport to `375 x 667`

3. **Observe Time Column Behavior:**
   - Look at the schedule grid
   - Find the first column (time column with slots like "Slot 1", "08:00-09:00")
   - Scroll horizontally to the RIGHT
   - **What to observe:** Does the time column scroll off-screen to the left?

4. **Verify Computed Styles:**
   - Right-click on a time column cell (the first column in tbody)
   - Select "Inspect"
   - In the Styles panel, check Computed tab
   - Look for `position` property
   - **Expected:** `position: static` (NOT sticky)

### Expected Result: ✅ PASS
- Time column scrolls WITH the table content (goes off-screen to the left)
- Time column has `position: static`
- This is the CORRECT behavior for Schedule Builder

### Your Observations:
```
Time column behavior: [scrolls naturally / stays fixed / other]
Computed position value: [static / sticky / other]
Test Result: [PASS / FAIL]
Notes:
```

---

## Test B: Desktop Layout Preservation (All Pages) ✅

**What we're testing:** All desktop layouts should display correctly and remain unchanged after the fix.

### Steps for Each Page:

1. **Set Desktop Viewport:**
   - Close device toolbar if open (Ctrl+Shift+M)
   - Resize browser to full width (>768px)
   - Or set viewport to `1920 x 1080`

2. **Test Each Page:**

#### B1. Availability Page
- URL: `http://localhost/availability.php`
- Observe: Time column position, overall layout
- Expected: Displays correctly with no issues
- Result: [ ]

#### B2. Attendance Page
- URL: `http://localhost/attendance.php`
- Observe: Time column position, attendance table
- Expected: Displays correctly with no issues
- Result: [ ]

#### B3. Students Page
- URL: `http://localhost/students.php`
- Observe: Time column position, student schedule
- Expected: Displays correctly with no issues
- Result: [ ]

#### B4. Doctor Page
- URL: `http://localhost/doctor.php`
- Observe: Time column position, teacher schedule
- Expected: Displays correctly with no issues
- Result: [ ]

#### B5. Schedule Builder Desktop
- URL: `http://localhost/schedule_builder.php`
- Observe: Time column position, builder interface
- Expected: Displays correctly with no issues
- Result: [ ]

### Expected Result: ✅ PASS (All Pages)
- All desktop layouts display correctly
- Time columns have appropriate positioning
- No visual issues or layout problems

### Your Observations:
```
Desktop layouts status: [all working / issues found]
Any visual problems: [none / describe]
Test Result: [PASS / FAIL]
Notes:
```

---

## Test C1: Horizontal Scrolling Works on All Pages (Mobile) ✅

**What we're testing:** Horizontal scrolling functionality should work smoothly on all pages.

### Steps:

1. **Switch to Mobile View:**
   - Press `Ctrl+Shift+M` to toggle device toolbar
   - Select "iPhone SE" or set viewport to `375 x 667`

2. **Test Scrolling on Each Page:**

#### Availability Page
- URL: `http://localhost/availability.php`
- Try: Drag scroll horizontally on the schedule grid
- Try: Use mouse wheel to scroll
- Expected: Smooth horizontal scrolling
- Result: [ ]

#### Attendance Page
- URL: `http://localhost/attendance.php`
- Try: Drag scroll horizontally
- Expected: Smooth horizontal scrolling
- Result: [ ]

#### Students Page
- URL: `http://localhost/students.php`
- Try: Drag scroll horizontally
- Expected: Smooth horizontal scrolling
- Result: [ ]

#### Doctor Page
- URL: `http://localhost/doctor.php`
- Try: Drag scroll horizontally
- Expected: Smooth horizontal scrolling
- Result: [ ]

#### Schedule Builder
- URL: `http://localhost/schedule_builder.php`
- Try: Drag scroll horizontally
- Expected: Smooth horizontal scrolling
- Result: [ ]

### Expected Result: ✅ PASS (All Pages)
- Horizontal scrolling works smoothly
- No lag or stuttering
- Schedule content scrolls correctly

### Your Observations:
```
Scrolling on all pages: [works smoothly / issues found]
Any problems: [none / describe]
Test Result: [PASS / FAIL]
Notes:
```

---

## Test C2: Touch Momentum and Visual Feedback ✅

**What we're testing:** Touch interactions and visual feedback should work correctly.

### Steps:

1. **Mobile View:**
   - Ensure device toolbar is active (Ctrl+Shift+M)
   - Viewport: `375 x 667`

2. **Test on Availability Page:**
   - URL: `http://localhost/availability.php`

3. **Test Scrolling Momentum:**
   - Click and drag quickly on the schedule grid
   - Release
   - Observe: Does it continue scrolling and decelerate smoothly?

4. **Test Visual Feedback:**
   - Click/tap on schedule cells
   - Observe: Do cells have visual feedback (scale effect, color change)?
   - Check console (F12 > Console): Any JavaScript errors?

### Expected Result: ✅ PASS
- Momentum scrolling works smoothly
- Visual feedback appears on interaction
- No JavaScript errors

### Your Observations:
```
Momentum scrolling: [smooth / jerky / none]
Visual feedback: [present / missing]
Console errors: [none / list errors]
Test Result: [PASS / FAIL]
Notes:
```

---

## Test D1: Schedule Functionality Preservation ✅

**What we're testing:** Schedule-related functionality should work correctly on all pages.

### Steps:

1. **Test on Mobile and Desktop:**
   - Test each page in both viewports

2. **Verify Functionality:**

#### Data Display
- Schedule data appears correctly in cells
- Time labels are readable
- Day headers are visible
- Professor/student information displays

#### Interactions (if applicable)
- Click on schedule cells
- Select time slots
- View professor/student details
- Check for JavaScript errors in console

3. **Test Each Page:**
   - availability.php: [ ]
   - attendance.php: [ ]
   - students.php: [ ]
   - doctor.php: [ ]
   - schedule_builder.php: [ ]

### Expected Result: ✅ PASS (All Pages)
- All schedule data displays correctly
- Interactions work as expected
- No JavaScript errors

### Your Observations:
```
Data display: [correct / issues found]
Interactions: [working / broken]
Console errors: [none / list errors]
Test Result: [PASS / FAIL]
Notes:
```

---

## Summary of Baseline Test Results

### Test A1: Schedule Builder Mobile Time Column
- **Expected:** Time column scrolls naturally (position: static)
- **Result:** [ ]

### Test B: Desktop Layout Preservation (All Pages)
- **Expected:** All desktop layouts display correctly
- **Result:** [ ]

### Test C1: Horizontal Scrolling (Mobile, All Pages)
- **Expected:** Smooth horizontal scrolling
- **Result:** [ ]

### Test C2: Touch Momentum and Visual Feedback
- **Expected:** Smooth momentum, visual feedback present
- **Result:** [ ]

### Test D1: Schedule Functionality (All Pages)
- **Expected:** All functionality works correctly
- **Result:** [ ]

---

## Overall Assessment

**All tests should PASS on the UNFIXED code** because these tests verify existing working behavior that must be preserved.

### Final Checklist:
- [ ] Test A1: Schedule Builder time column scrolls naturally ✅
- [ ] Test B: All desktop layouts display correctly ✅
- [ ] Test C1: Horizontal scrolling works on all pages ✅
- [ ] Test C2: Touch interactions work correctly ✅
- [ ] Test D1: Schedule functionality preserved ✅

**Once all tests PASS, the baseline is established. After implementing the fix (Task 3), these SAME tests should still PASS to confirm no regressions.**

---

## Next Steps

After completing these baseline tests:
1. Document results in preservation-tests.md (Run 1 section)
2. Proceed to Task 3 (implement CSS fix)
3. Re-run these SAME tests on the FIXED code
4. Confirm all tests still PASS (preservation verified)
