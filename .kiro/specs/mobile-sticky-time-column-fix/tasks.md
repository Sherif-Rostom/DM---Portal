# Implementation Plan

- [x] 1. Write bug condition exploration test
  - **Property 1: Bug Condition** - Mobile Time Column Sticky Positioning
  - **CRITICAL**: This test MUST FAIL on unfixed code - failure confirms the bug exists
  - **DO NOT attempt to fix the test or the code when it fails**
  - **NOTE**: This test encodes the expected behavior - it will validate the fix when it passes after implementation
  - **GOAL**: Surface counterexamples that demonstrate the bug exists
  - **Manual Testing Approach**: Use browser DevTools to resize viewport to mobile width (≤768px) and observe time column behavior during horizontal scrolling
  - Test implementation details from Bug Condition in design:
    - Open availability.php on mobile viewport (max-width: 768px), scroll horizontally right
    - Observe: time column scrolls off-screen or overlaps day content (DEFECT)
    - Open attendance.php on mobile viewport, scroll horizontally right
    - Observe: time column scrolls with content or overlaps day columns (DEFECT)
    - Open students.php on mobile viewport, scroll horizontally right
    - Observe: time column scrolls with content or overlaps day columns (DEFECT)
    - Open doctor.php on mobile viewport, scroll horizontally right
    - Observe: time column scrolls with content or overlaps day columns (DEFECT)
  - The test assertions should match the Expected Behavior Properties from design:
    - Time column SHOULD have `position: sticky` with `left: 0`
    - Time column SHOULD remain visible on the left during horizontal scrolling
    - Time column SHOULD NOT overlap day column content
  - Run test on UNFIXED code (css/style.css without page-specific mobile overrides)
  - **EXPECTED OUTCOME**: Test FAILS (this is correct - it proves the bug exists)
  - Document counterexamples found to understand root cause:
    - Expected: Time columns have `position: static !important` from global mobile rule at line ~10573
    - Expected: No page-specific overrides exist to restore sticky behavior
    - Expected: Schedule Builder's time column correctly scrolls (baseline for comparison)
  - Mark task complete when test is written, run, and failure is documented
  - _Requirements: 1.1, 1.2, 1.3, 1.4_

- [x] 2. Write preservation property tests (BEFORE implementing fix)
  - **Property 2: Preservation** - Schedule Builder and Desktop Layout Preservation
  - **IMPORTANT**: Follow observation-first methodology
  - Observe behavior on UNFIXED code for non-buggy inputs:
    - Open schedule_builder.php on mobile viewport (max-width: 768px), scroll horizontally
    - Observe: time column scrolls naturally with table content (position: static applies)
    - This is CORRECT behavior - Schedule Builder intentionally has non-sticky time columns
    - Open all five pages (availability.php, attendance.php, students.php, doctor.php, schedule_builder.php) on desktop viewport (>768px)
    - Observe: all desktop layouts display correctly with proper time column positioning
    - Observe: horizontal scrolling works smoothly, touch interactions function correctly
  - Write manual test cases capturing observed behavior patterns from Preservation Requirements:
    - Schedule Builder mobile: time column SHOULD continue to scroll with content (position: static)
    - Desktop layouts (viewport >768px): all pages SHOULD display identically to unfixed code
    - Horizontal scrolling functionality SHOULD work on all pages
    - Touch momentum scrolling and visual feedback SHOULD function identically
  - Manual testing is appropriate because:
    - Only CSS changes are involved (no JavaScript logic)
    - Desktop layouts are completely unaffected (media query doesn't apply)
    - Schedule Builder has no override, so global rule continues to apply
    - Visual inspection can quickly confirm no regressions
  - Run tests on UNFIXED code
  - **EXPECTED OUTCOME**: Tests PASS (this confirms baseline behavior to preserve)
  - Mark task complete when tests are written, run, and passing on unfixed code
  - _Requirements: 3.1, 3.2, 3.3, 3.4_

- [x] 3. Fix for mobile sticky time column overlap

  - [x] 3.1 Add CSS override for body.availability-view mobile
    - Open css/style.css
    - Locate the closing brace of the global mobile media query (after line ~10610)
    - Add page-specific mobile override for body.availability-view AFTER the global media query:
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
    - Ensure override uses `!important` to override the global rule's `!important`
    - Ensure override appears AFTER global mobile media query for proper CSS cascade
    - _Bug_Condition: input.page = 'availability.php' AND input.device = mobile AND input.action = horizontal_scroll_
    - _Expected_Behavior: timeColumn.position = 'sticky' with left: 0, no overlap with day columns_
    - _Preservation: Schedule Builder continues to use position: static on mobile, desktop layouts unchanged_
    - _Requirements: 2.1, 3.1, 3.2_

  - [x] 3.2 Add CSS override for body.students-view mobile
    - In css/style.css, after the body.availability-view override
    - Add page-specific mobile override for body.students-view (used by attendance.php and students.php):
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
    - Note: This override applies to both attendance.php and students.php (both use body.students-view)
    - _Bug_Condition: input.page IN ['attendance.php', 'students.php'] AND input.device = mobile AND input.action = horizontal_scroll_
    - _Expected_Behavior: timeColumn.position = 'sticky' with left: 0, no overlap with day columns_
    - _Preservation: Schedule Builder continues to use position: static on mobile, desktop layouts unchanged_
    - _Requirements: 2.2, 2.3, 3.1, 3.2_

  - [x] 3.3 Add CSS override for body.doctor-view mobile
    - In css/style.css, after the body.students-view override
    - Add page-specific mobile override for body.doctor-view (teacher schedule):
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
    - DO NOT add override for body.dashboard (Schedule Builder) - it should continue using the global position: static rule
    - _Bug_Condition: input.page = 'doctor.php' AND input.device = mobile AND input.action = horizontal_scroll_
    - _Expected_Behavior: timeColumn.position = 'sticky' with left: 0, no overlap with day columns_
    - _Preservation: Schedule Builder continues to use position: static on mobile, desktop layouts unchanged_
    - _Requirements: 2.4, 3.1, 3.2_

  - [x] 3.4 Verify bug condition exploration test now passes
    - **Property 1: Expected Behavior** - Mobile Time Column Sticky Positioning
    - **IMPORTANT**: Re-run the SAME test from task 1 - do NOT write a new test
    - The test from task 1 encodes the expected behavior
    - When this test passes, it confirms the expected behavior is satisfied
    - Run bug condition exploration test from step 1:
      - Open availability.php on mobile viewport (≤768px), scroll horizontally right
      - Verify: time column stays fixed on the left with sticky positioning
      - Verify: time column does NOT overlap day column content
      - Open attendance.php on mobile viewport, scroll horizontally right
      - Verify: time column stays fixed on the left with sticky positioning
      - Open students.php on mobile viewport, scroll horizontally right
      - Verify: time column stays fixed on the left with sticky positioning
      - Open doctor.php on mobile viewport, scroll horizontally right
      - Verify: time column stays fixed on the left with sticky positioning
    - Inspect computed styles in DevTools to confirm:
      - `position: sticky` (not static)
      - `left: 0`
      - `z-index: 11`
      - Background blur and shadow effects applied
    - **EXPECTED OUTCOME**: Test PASSES (confirms bug is fixed)
    - _Requirements: 2.1, 2.2, 2.3, 2.4_

  - [x] 3.5 Verify preservation tests still pass
    - **Property 2: Preservation** - Schedule Builder and Desktop Layout Preservation
    - **IMPORTANT**: Re-run the SAME tests from task 2 - do NOT write new tests
    - Run preservation property tests from step 2:
      - **Schedule Builder Mobile**: Open schedule_builder.php on mobile viewport (≤768px), scroll horizontally
      - Verify: time column STILL scrolls naturally with content (position: static preserved)
      - Verify: NO sticky positioning applied to Schedule Builder
      - **Desktop Layouts**: Open all five pages on desktop viewport (>768px)
      - Verify: availability.php desktop layout unchanged
      - Verify: attendance.php desktop layout unchanged
      - Verify: students.php desktop layout unchanged
      - Verify: doctor.php desktop layout unchanged
      - Verify: schedule_builder.php desktop layout unchanged
      - **Horizontal Scrolling**: Test touch gestures and momentum scrolling on mobile for all pages
      - Verify: scrolling behavior functions identically to unfixed code
    - **EXPECTED OUTCOME**: Tests PASS (confirms no regressions)
    - Confirm all tests still pass after fix (no regressions)
    - _Requirements: 3.1, 3.2, 3.3, 3.4_

- [x] 4. Checkpoint - Ensure all tests pass
  - Verify bug condition test (Property 1) passes: sticky time columns on four affected mobile pages
  - Verify preservation tests (Property 2) pass: Schedule Builder and desktop layouts unchanged
  - Test cross-browser compatibility (Chrome, Firefox, Safari) for sticky positioning
  - Test various mobile viewport widths (320px, 375px, 414px, 768px) to verify media query behavior
  - Test with different schedule grid configurations (various numbers of days and time slots)
  - If any issues arise, document them and ask the user for guidance
