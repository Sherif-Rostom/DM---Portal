# Mobile Sticky Time Column Fix - Bugfix Design

## Overview

On mobile devices (max-width: 768px), a global CSS rule in style.css (line ~10573) sets all schedule grid time columns to `position: static !important`, which causes them to scroll naturally with the table instead of staying fixed on the left. This works correctly for Schedule Builder (body.dashboard), which intentionally has non-sticky time columns. However, four other pages need sticky time columns that remain fixed on the left during horizontal scrolling: Availability (body.availability-view), Attendance (body.students-view), Student Schedule (body.students-view), and Teacher Schedule (body.doctor-view).

The fix follows the pattern already established in the codebase at lines 8890-8906 for body.students-view desktop overrides. We will add page-specific mobile overrides AFTER the global mobile media query (after line ~10610) to restore sticky positioning for these four affected pages while preserving Schedule Builder's working behavior.

## Glossary

- **Bug_Condition (C)**: The condition that triggers the bug - when a user scrolls horizontally on a mobile device on one of the four affected pages, the time column scrolls with the content instead of staying fixed
- **Property (P)**: The desired behavior when horizontal scrolling occurs - the time column should remain fixed on the left with `position: sticky` and not overlap day column content
- **Preservation**: Schedule Builder's existing non-sticky behavior and desktop layouts that must remain unchanged by the fix
- **Time Column**: The first column of schedule tables (tbody th) containing time slot labels (e.g., "Slot 1", "08:00-09:00")
- **Global Mobile Rule**: The CSS rule at line ~10573 in style.css that sets `.schedule-grid tbody th { position: static !important; }` for all pages on mobile
- **Page-Specific Override**: CSS rules that target specific body classes to override the global mobile rule

## Bug Details

### Bug Condition

The bug manifests when a user views schedule tables on mobile devices and scrolls horizontally on four specific pages. The global mobile CSS rule at line ~10573 removes sticky positioning from time columns, causing them to scroll with the table content. While this is intentional for Schedule Builder, it creates overlap issues on the other four pages that expect sticky time columns.

**Formal Specification:**
```
FUNCTION isBugCondition(input)
  INPUT: input of type PageView where
    input.page ∈ {availability.php, attendance.php, students.php, doctor.php}
    input.device = mobile (max-width: 768px)
    input.action = horizontal_scroll
  OUTPUT: boolean
  
  RETURN input.page IN ['availability.php', 'attendance.php', 'students.php', 'doctor.php']
         AND input.viewport.width <= 768
         AND input.action = horizontal_scroll
         AND timeColumn.position = 'static' (current defective behavior)
END FUNCTION
```

### Examples

- **Availability Page (body.availability-view)**: User scrolls right to view Wednesday's schedule, but the time column (Slot 1, Slot 2, etc.) scrolls left off-screen, and when scrolling further, it overlaps Tuesday's content
- **Attendance Page (body.students-view)**: User scrolls to see student attendance on Friday, but the time column moves with the scroll and overlaps Thursday's data
- **Student Schedule (body.students-view via students.php)**: User scrolls to check Thursday classes, but time labels scroll away and overlap Wednesday when returning
- **Teacher Schedule (body.doctor-view)**: User scrolls to view later days in the week, but time slots scroll with the content and overlap earlier days
- **Edge case - Schedule Builder (body.dashboard)**: Time column correctly scrolls with content (not sticky) - this behavior MUST be preserved

## Expected Behavior

### Preservation Requirements

**Unchanged Behaviors:**
- Schedule Builder (body.dashboard) time column must continue to scroll naturally with the table (position: static on mobile)
- Desktop layouts (viewport > 768px) must remain completely unchanged for all pages
- The global mobile rule must remain in place as the default behavior
- Horizontal scrolling functionality must continue to work on all pages
- Touch momentum scrolling and visual feedback must continue to function

**Scope:**
All inputs that do NOT involve the four affected pages on mobile devices should be completely unaffected by this fix. This includes:
- Schedule Builder's mobile behavior (keeps position: static)
- All desktop layouts (viewport > 768px)
- Other mobile page layouts that don't use schedule grids
- JavaScript functionality related to scrolling

## Hypothesized Root Cause

Based on the code analysis, the root cause is clear:

1. **Global Mobile Override**: The CSS rule at line ~10573 applies `position: static !important` to ALL schedule grid time columns on mobile devices:
   ```css
   @media (max-width: 768px) {
     .schedule-grid tbody th {
       position: static !important; /* Remove sticky */
     }
   }
   ```

2. **Missing Page-Specific Overrides**: Unlike desktop styles (where body.students-view has sticky overrides at lines 8890-8906), there are NO page-specific mobile overrides to restore sticky positioning for pages that need it

3. **CSS Specificity Issue**: The global rule uses `!important`, so any override must also use `!important` and appear AFTER the media query in the CSS file to take precedence

4. **Working Reference**: Schedule Builder works correctly because its design intentionally uses non-sticky time columns, so the global rule produces the desired behavior

## Correctness Properties

Property 1: Bug Condition - Sticky Time Column on Mobile

_For any_ page view where the user is on a mobile device (max-width: 768px) viewing one of the four affected pages (availability.php, attendance.php, students.php, doctor.php) and performs horizontal scrolling, the time column SHALL maintain `position: sticky` with `left: 0`, remain visible on the left side of the viewport, and NOT overlap day column content as it scrolls.

**Validates: Requirements 2.1, 2.2, 2.3, 2.4**

Property 2: Preservation - Schedule Builder and Desktop Behavior

_For any_ page view where the user is NOT on one of the four affected mobile pages (either viewing Schedule Builder on mobile, or viewing any page on desktop with viewport > 768px), the fixed code SHALL produce exactly the same time column behavior as the original code, preserving non-sticky scrolling for Schedule Builder and unchanged desktop layouts for all pages.

**Validates: Requirements 3.1, 3.2, 3.3, 3.4**

## Fix Implementation

### Changes Required

**File**: `css/style.css`

**Location**: After the closing brace of the mobile media query (after line ~10610), before theme-specific overrides

**Specific Changes**:

1. **Add Page-Specific Mobile Override for body.availability-view**:
   ```css
   /* Override: Availability page needs sticky time column on mobile */
   @media (max-width: 768px) {
     body.availability-view .schedule-grid tbody th,
     body.availability-view .schedule-grid tbody tr > :first-child {
       position: sticky !important;
       position: -webkit-sticky !important;
       left: 0 !important;
       z-index: 11 !important;
       background: var(--surface-2) !important;
       backdrop-filter: blur(24px) saturate(180%) !important;
       -webkit-backdrop-filter: blur(24px) saturate(180%) !important;
       box-shadow: 2px 0 8px rgba(0, 0, 0, 0.08) !important;
     }
   }
   ```

2. **Add Page-Specific Mobile Override for body.students-view** (used by attendance.php and students.php):
   ```css
   /* Override: Students view (attendance.php, students.php) needs sticky time column on mobile */
   @media (max-width: 768px) {
     body.students-view .schedule-grid tbody th,
     body.students-view .schedule-grid tbody tr > :first-child {
       position: sticky !important;
       position: -webkit-sticky !important;
       left: 0 !important;
       z-index: 11 !important;
       background: var(--surface-2) !important;
       backdrop-filter: blur(24px) saturate(180%) !important;
       -webkit-backdrop-filter: blur(24px) saturate(180%) !important;
       box-shadow: 2px 0 8px rgba(0, 0, 0, 0.08) !important;
     }
   }
   ```

3. **Add Page-Specific Mobile Override for body.doctor-view**:
   ```css
   /* Override: Doctor view (teacher schedule) needs sticky time column on mobile */
   @media (max-width: 768px) {
     body.doctor-view .schedule-grid tbody th,
     body.doctor-view .schedule-grid tbody tr > :first-child {
       position: sticky !important;
       position: -webkit-sticky !important;
       left: 0 !important;
       z-index: 11 !important;
       background: var(--surface-2) !important;
       backdrop-filter: blur(24px) saturate(180%) !important;
       -webkit-backdrop-filter: blur(24px) saturate(180%) !important;
       box-shadow: 2px 0 8px rgba(0, 0, 0, 0.08) !important;
     }
   }
   ```

4. **DO NOT modify Schedule Builder**: body.dashboard should NOT receive any override, allowing the global `position: static` rule to continue applying to it

5. **Placement**: These overrides MUST be placed AFTER the global mobile media query closes (after line ~10610) to ensure they take precedence due to CSS cascade order

## Testing Strategy

### Validation Approach

The testing strategy follows a two-phase approach: first, surface counterexamples that demonstrate the bug on unfixed code by testing mobile time column behavior, then verify the fix works correctly on the four affected pages while preserving Schedule Builder's existing behavior.

### Exploratory Bug Condition Checking

**Goal**: Surface counterexamples that demonstrate the bug BEFORE implementing the fix. Confirm that the global mobile rule at line ~10573 is causing time columns to scroll instead of staying sticky. If we refute, we will need to re-hypothesize.

**Test Plan**: Manually test each affected page on mobile viewport (max-width: 768px) by opening DevTools and resizing the viewport. Scroll horizontally and observe whether the time column stays fixed or scrolls with the content. Run these tests on the UNFIXED code to observe failures.

**Test Cases**:
1. **Availability Page Mobile Test**: Open availability.php on mobile viewport, scroll right (will fail - time column scrolls off-screen)
2. **Attendance Page Mobile Test**: Open attendance.php on mobile viewport, scroll right (will fail - time column scrolls with content)
3. **Students Page Mobile Test**: Open students.php on mobile viewport, scroll right (will fail - time column scrolls with content)
4. **Doctor Page Mobile Test**: Open doctor.php on mobile viewport, scroll right (will fail - time column scrolls with content)
5. **Schedule Builder Baseline**: Open schedule_builder.php on mobile viewport, scroll right (should pass - time column correctly scrolls with content)

**Expected Counterexamples**:
- Time columns on availability.php, attendance.php, students.php, and doctor.php scroll with the table instead of staying fixed
- Possible causes: global mobile rule at line ~10573 sets `position: static !important`, no page-specific overrides exist to restore sticky behavior

### Fix Checking

**Goal**: Verify that for all inputs where the bug condition holds (mobile viewport on affected pages), the fixed function produces the expected behavior (sticky time column).

**Pseudocode:**
```
FOR ALL input WHERE isBugCondition(input) DO
  result := renderScheduleTable_fixed(input)
  ASSERT result.timeColumn.position = 'sticky'
         AND result.timeColumn.left = 0
         AND result.timeColumn.zIndex = 11
         AND result.timeColumn.overlaps = false
END FOR
```

**Test Plan**: After applying CSS overrides, test each affected page on mobile viewport (max-width: 768px) and verify time column stays fixed on the left during horizontal scrolling.

**Test Cases**:
1. **Availability Fixed**: Scroll right on availability.php mobile - time column stays visible on left
2. **Attendance Fixed**: Scroll right on attendance.php mobile - time column stays visible on left
3. **Students Fixed**: Scroll right on students.php mobile - time column stays visible on left
4. **Doctor Fixed**: Scroll right on doctor.php mobile - time column stays visible on left
5. **Visual Verification**: Time column should have backdrop blur and shadow effect as specified in the override CSS

### Preservation Checking

**Goal**: Verify that for all inputs where the bug condition does NOT hold (Schedule Builder mobile, or any page on desktop), the fixed function produces the same result as the original function.

**Pseudocode:**
```
FOR ALL input WHERE NOT isBugCondition(input) DO
  ASSERT renderScheduleTable_original(input) = renderScheduleTable_fixed(input)
END FOR
```

**Testing Approach**: Manual testing is sufficient for preservation checking because:
- Only CSS changes are involved (no JavaScript logic)
- Desktop layouts are completely unaffected (media query doesn't apply)
- Schedule Builder has no override, so global rule continues to apply
- Visual inspection can quickly confirm no regressions

**Test Plan**: Observe behavior on UNFIXED code first for Schedule Builder and desktop layouts, then verify the FIXED code produces identical results.

**Test Cases**:
1. **Schedule Builder Mobile Preservation**: Observe schedule_builder.php on mobile (unfixed) - time column scrolls with content. After fix, verify identical behavior (time column still scrolls with content)
2. **Desktop Layout Preservation**: Observe all five pages on desktop viewport (>768px) on unfixed code. After fix, verify all desktop layouts are pixel-identical
3. **Touch Interaction Preservation**: Verify horizontal scrolling, touch momentum, and visual feedback continue working identically on all pages
4. **Other Pages Preservation**: Verify pages without schedule grids (dashboard, reports, etc.) are completely unaffected

### Unit Tests

- Manual visual testing of time column positioning on mobile viewport for each affected page
- Manual verification of Schedule Builder's continued non-sticky behavior on mobile
- Manual verification of desktop layouts remaining unchanged on all pages
- Cross-browser testing (Chrome, Firefox, Safari) to ensure sticky positioning works consistently

### Property-Based Tests

- Not applicable for this CSS-only bugfix (no JavaScript logic to test with property-based testing)
- Manual testing with various viewport widths (320px, 375px, 414px, 768px) to verify media query boundary behavior
- Manual testing with various schedule grid configurations (different numbers of days, time slots) to ensure sticky positioning works across all content variations

### Integration Tests

- Test complete horizontal scrolling workflow on mobile for all four affected pages
- Test switching between affected pages and Schedule Builder to verify different sticky behaviors
- Test viewport resizing from desktop to mobile and back to verify responsive behavior
- Test touch gestures (swipe, momentum scroll, tap) continue working correctly with sticky time columns
