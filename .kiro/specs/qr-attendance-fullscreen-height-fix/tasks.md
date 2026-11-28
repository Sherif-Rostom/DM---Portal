# Implementation Plan

- [x] 1. Write bug condition exploration test
  - **Property 1: Bug Condition** - Fullscreen List Height Reverts to 320px After Refresh
  - **CRITICAL**: This test MUST FAIL on unfixed code - failure confirms the bug exists
  - **DO NOT attempt to fix the test or the code when it fails**
  - **NOTE**: This test encodes the expected behavior - it will validate the fix when it passes after implementation
  - **GOAL**: Surface counterexamples that demonstrate the bug exists
  - **Scoped PBT Approach**: Scope the property to the concrete failing case - fullscreen mode active with renderQRStudentList() being called
  - Test implementation details from Bug Condition in design:
    - Simulate opening QR attendance modal
    - Activate fullscreen mode (set qrIsFullscreen = true)
    - Call renderQRStudentList() to simulate polling refresh
    - Assert #qrStudentList maintains max-height: none and flex: 1 1 auto
    - Assert visualHeightFillsContainer for #qrStudentList
  - The test assertions should match the Expected Behavior Properties from design (requirements 2.1, 2.2, 2.3)
  - Run test on UNFIXED code in js/attendance.js
  - **EXPECTED OUTCOME**: Test FAILS (this is correct - it proves the bug exists)
  - Document counterexamples found:
    - Expected: max-height should be "none" in fullscreen
    - Actual: max-height reverts to "320px" after renderQRStudentList()
    - Root cause: inline style from modal HTML template persists after innerHTML replacement
  - Mark task complete when test is written, run, and failure is documented
  - _Requirements: 1.1, 1.2, 1.3_

- [x] 2. Write preservation property tests (BEFORE implementing fix)
  - **Property 2: Preservation** - Normal Mode Height and Toggle Behavior
  - **IMPORTANT**: Follow observation-first methodology
  - Observe behavior on UNFIXED code for non-fullscreen mode interactions:
    - Normal mode maintains max-height: 320px with scrolling
    - Fullscreen toggle correctly switches between layouts
    - Student list updates work correctly in both modes
    - Filter button works correctly in both modes
  - Write property-based tests capturing observed behavior patterns from Preservation Requirements:
    - Test: For all states where qrIsFullscreen == false, #qrStudentList has max-height: 320px
    - Test: For all fullscreen toggles (on/off cycles), normal mode returns to 320px height
    - Test: For all student list updates in normal mode, height remains 320px
    - Test: For all filter toggles in normal mode, height remains 320px
  - Property-based testing generates many test cases for stronger guarantees
  - Run tests on UNFIXED code in js/attendance.js
  - **EXPECTED OUTCOME**: Tests PASS (this confirms baseline behavior to preserve)
  - Mark task complete when tests are written, run, and passing on unfixed code
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [ ] 3. Fix for fullscreen student list height reversion bug

  - [x] 3.1 Remove inline max-height from modal HTML template
    - Open js/attendance.js
    - Locate openQRAttendanceModal() function (around line 80-150)
    - Find the modal HTML template where #qrStudentList is defined (around line 132)
    - Change: `<div id="qrStudentList" style="max-height:320px; overflow-y:auto; ..."`
    - To: `<div id="qrStudentList" class="qr-student-list" style="overflow-y:auto; ..."`
    - Remove the `max-height:320px` from inline style
    - Add CSS class `qr-student-list` for CSS-based height management
    - _Bug_Condition: isBugCondition(state) where state.qrIsFullscreen == true AND state.renderCalled == true_
    - _Expected_Behavior: #qrStudentList maintains max-height: none and flex: 1 1 auto in fullscreen mode_
    - _Preservation: Normal mode must continue to display 320px max-height via CSS class_
    - _Requirements: 1.1, 2.1, 2.2, 2.3, 3.1_

  - [x] 3.2 Add CSS rule for normal mode height
    - In openQRAttendanceModal() function's <style> block (or style.css)
    - Add CSS rule: `.qr-student-list { max-height: 320px; }`
    - This provides the default 320px height for normal mode via CSS instead of inline style
    - Verify CSS specificity allows fullscreen JavaScript styles with !important to override
    - _Bug_Condition: Removes inline style conflict that prevented fullscreen override_
    - _Expected_Behavior: Normal mode gets 320px from CSS, fullscreen overrides with JavaScript_
    - _Preservation: Normal mode behavior unchanged, just moved from inline to CSS_
    - _Requirements: 2.1, 2.2, 3.1, 3.2_

  - [x] 3.3 Enhance applyFullscreenStyles() for robust override
    - Locate applyFullscreenStyles() function in js/attendance.js (around line 281)
    - Find the fullscreen styling code for #qrStudentList (around line 317)
    - Verify current code uses !important: `studentList.style.cssText += "; max-height: none !important; flex: 1 1 auto !important; ..."`
    - Optionally refactor to use setProperty() for clarity:
      ```javascript
      studentList.style.setProperty('max-height', 'none', 'important');
      studentList.style.setProperty('flex', '1 1 auto', 'important');
      studentList.style.setProperty('min-height', '0', 'important');
      studentList.style.setProperty('height', 'auto', 'important');
      ```
    - Ensure fullscreen styles use !important flag to override any CSS rules
    - _Bug_Condition: Ensures JavaScript can override CSS class rule in fullscreen mode_
    - _Expected_Behavior: Fullscreen styles reliably override normal mode CSS_
    - _Preservation: Normal mode unaffected by fullscreen style implementation_
    - _Requirements: 2.1, 2.2, 2.3_

  - [x] 3.4 Optimize reapplyFullscreenStylesIfNeeded() timing
    - Locate reapplyFullscreenStylesIfNeeded() function in js/attendance.js (around line 537)
    - Current implementation uses: `setTimeout(() => applyFullscreenStyles(modal, true), 100)`
    - Since inline style conflict is removed, reduce delay or remove setTimeout
    - Change to: `setTimeout(() => applyFullscreenStyles(modal, true), 0)` for next tick execution
    - Or call directly without setTimeout: `applyFullscreenStyles(modal, true)`
    - Test both approaches to determine which is more reliable
    - _Bug_Condition: Ensures fullscreen styles are reapplied immediately after innerHTML replacement_
    - _Expected_Behavior: No delay in reapplying fullscreen height after renderQRStudentList()_
    - _Preservation: Normal mode does not trigger this function (qrIsFullscreen check)_
    - _Requirements: 1.2, 2.2, 2.3_

  - [x] 3.5 Verify reset behavior in normal mode
    - In applyFullscreenStyles() function when isFullscreen === false (around line 380+)
    - Ensure the reset removes all fullscreen style overrides:
      ```javascript
      studentList.style.maxHeight = ""; // Falls back to CSS class rule (320px)
      studentList.style.flex = "";
      studentList.style.minHeight = "";
      studentList.style.height = "";
      ```
    - This allows the .qr-student-list CSS class rule to apply (320px)
    - Test toggling fullscreen off multiple times to verify clean reset
    - _Bug_Condition: N/A (only affects reset behavior)_
    - _Expected_Behavior: Normal mode restores 320px height via CSS class_
    - _Preservation: Normal mode height behavior must remain exactly as before_
    - _Requirements: 3.1, 3.2_

  - [x] 3.6 Verify bug condition exploration test now passes
    - **Property 1: Expected Behavior** - Fullscreen List Maintains Full Height After Refresh
    - **IMPORTANT**: Re-run the SAME test from task 1 - do NOT write a new test
    - The test from task 1 encodes the expected behavior
    - When this test passes, it confirms the expected behavior is satisfied
    - Run bug condition exploration test from step 1 on FIXED code
    - **EXPECTED OUTCOME**: Test PASSES (confirms bug is fixed)
    - Verify assertions:
      - #qrStudentList has max-height: none in fullscreen after renderQRStudentList()
      - #qrStudentList has flex: 1 1 auto in fullscreen
      - Visual height fills container without reverting to 320px
    - _Requirements: 2.1, 2.2, 2.3_

  - [~] 3.7 Verify preservation tests still pass
    - **Property 2: Preservation** - Normal Mode and Toggle Behavior Unchanged
    - **IMPORTANT**: Re-run the SAME tests from task 2 - do NOT write new tests
    - Run preservation property tests from step 2 on FIXED code
    - **EXPECTED OUTCOME**: Tests PASS (confirms no regressions)
    - Verify all preservation requirements:
      - Normal mode maintains 320px max-height (3.1)
      - Fullscreen toggle works correctly (3.2)
      - Student list updates work in both modes (3.3)
      - Filter button works in both modes (3.4)
      - QR refresh interval unaffected (3.5)
    - Confirm all tests still pass after fix (no regressions introduced)

- [~] 4. Checkpoint - Ensure all tests pass
  - Run complete test suite (exploration + preservation tests)
  - Verify bug is fixed: fullscreen list height persists through polling refreshes
  - Verify no regressions: normal mode behavior unchanged
  - Test manually in browser:
    - Open QR attendance modal
    - Enter fullscreen mode
    - Wait for 15+ seconds (5+ polling cycles)
    - Verify list stays at full height without reverting
    - Exit fullscreen mode
    - Verify list returns to 320px with scrolling
    - Toggle fullscreen on/off multiple times
    - Verify consistent behavior
  - If any test fails, debug and fix before proceeding
  - Ask the user if questions arise or if manual verification is needed
