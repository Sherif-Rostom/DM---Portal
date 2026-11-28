# Implementation Plan

- [ ] 1. Write bug condition exploration test
  - **Property 1: Bug Condition** - QR Modal Fullscreen Grey Appearance
  - **CRITICAL**: This test MUST FAIL on unfixed code - failure confirms the bug exists
  - **DO NOT attempt to fix the test or the code when it fails**
  - **NOTE**: This test encodes the expected behavior - it will validate the fix when it passes after implementation
  - **GOAL**: Surface counterexamples that demonstrate the bug exists
  - **Scoped PBT Approach**: For this deterministic UI bug, scope the property to the concrete failing case: QR modal in fullscreen mode
  - Test implementation details from Bug Condition in design:
    - Verify the modal has class `qr-fullscreen-active`
    - Check computed style of `.modal-card` element
    - Assert backdrop-filter includes "blur(48px)", "saturate(180%)", and "brightness(1.05)"
  - The test assertions should match the Expected Behavior Properties from design:
    - `backdropFilter === "blur(48px) saturate(180%) brightness(1.05)"`
    - Visual appearance is bright and vibrant (can be verified via computed styles)
    - Glassmorphism effect is visible (backdrop-filter is applied)
  - Run test on UNFIXED code
  - **EXPECTED OUTCOME**: Test FAILS (this is correct - it proves the bug exists)
  - Document counterexamples found to understand root cause:
    - Expected backdrop-filter: "blur(48px) saturate(180%) brightness(1.05)"
    - Actual backdrop-filter: [will be determined when test runs]
    - Visual appearance: grey and dull instead of bright and vibrant
  - Mark task complete when test is written, run, and failure is documented
  - _Requirements: 1.1, 1.2, 1.3, 2.1, 2.2, 2.3_

- [ ] 2. Write preservation property tests (BEFORE implementing fix)
  - **Property 2: Preservation** - Non-Fullscreen Modal Behavior
  - **IMPORTANT**: Follow observation-first methodology
  - Observe behavior on UNFIXED code for non-buggy inputs:
    - QR modal in normal (non-fullscreen) mode
    - Schedule builder modal in fullscreen mode
    - Other application modals
    - Fullscreen toggle transitions
  - Write property-based tests capturing observed behavior patterns from Preservation Requirements:
    - **Preservation 1**: QR modal in normal mode maintains bright glassmorphism
    - **Preservation 2**: Schedule builder modal in fullscreen maintains correct appearance
    - **Preservation 3**: Fullscreen transitions remain smooth without visual artifacts
    - **Preservation 4**: Mobile/responsive behavior remains correct
  - Property-based testing generates many test cases for stronger guarantees
  - Run tests on UNFIXED code
  - **EXPECTED OUTCOME**: Tests PASS (this confirms baseline behavior to preserve)
  - Mark task complete when tests are written, run, and passing on unfixed code
  - _Requirements: 3.1, 3.2, 3.3, 3.4_

- [ ] 3. Fix QR Modal Fullscreen Grey Appearance

  - [ ] 3.1 Implement the CSS fix
    - Open `css/style.css`
    - Locate the existing `.modal-card` styling rules (around line 4343)
    - Add new CSS rule with high specificity:
      ```css
      /* Ensure QR modal maintains bright glassmorphism in fullscreen mode */
      #qrModalCard.qr-fullscreen-active .modal-card {
        backdrop-filter: blur(48px) saturate(180%) brightness(1.05) !important;
        -webkit-backdrop-filter: blur(48px) saturate(180%) brightness(1.05) !important;
      }
      ```
    - Place the rule after general `.modal-card` rules or in the QR-modal specific section
    - Save the file
    - _Bug_Condition: isBugCondition(state) = state.modalId === "qrModalCard" AND state.isFullscreen === true_
    - _Expected_Behavior: expectedBehavior(visualState) = visualState.backdropFilter === "blur(48px) saturate(180%) brightness(1.05)" AND visualState.appearance === "bright and vibrant"_
    - _Preservation: Normal mode appearance, other modals, fullscreen transitions, mobile behavior from Preservation Requirements_
    - _Requirements: 1.1, 1.2, 1.3, 2.1, 2.2, 2.3, 3.1, 3.2, 3.3, 3.4_

  - [ ] 3.2 Verify bug condition exploration test now passes
    - **Property 1: Expected Behavior** - QR Modal Fullscreen Bright Appearance
    - **IMPORTANT**: Re-run the SAME test from task 1 - do NOT write a new test
    - The test from task 1 encodes the expected behavior
    - When this test passes, it confirms the expected behavior is satisfied
    - Run bug condition exploration test from step 1
    - Open attendance page in browser
    - Click on a lecture slot
    - Click "Generate QR" button
    - Click "Fullscreen" button
    - Verify computed styles show correct backdrop-filter
    - Verify visual appearance is bright and vibrant
    - **EXPECTED OUTCOME**: Test PASSES (confirms bug is fixed)
    - _Requirements: 2.1, 2.2, 2.3_

  - [ ] 3.3 Verify preservation tests still pass
    - **Property 2: Preservation** - Non-Fullscreen Modal Behavior Unchanged
    - **IMPORTANT**: Re-run the SAME tests from task 2 - do NOT write new tests
    - Run preservation property tests from step 2
    - Test 1: QR modal in normal mode - should still be bright and vibrant
    - Test 2: Toggle fullscreen multiple times - transitions should be smooth
    - Test 3: Schedule builder modal in fullscreen - should still work correctly
    - Test 4: Mobile viewport - layout should still work correctly
    - **EXPECTED OUTCOME**: Tests PASS (confirms no regressions)
    - Confirm all tests still pass after fix (no regressions)

- [ ] 4. Checkpoint - Ensure all tests pass
  - Re-run all tests from tasks 1 and 2
  - Verify bug condition test (task 1) now passes
  - Verify all preservation tests (task 2) still pass
  - Perform visual inspection across different browsers (Chrome, Firefox, Safari if available)
  - Test on different viewport sizes (desktop, tablet, mobile)
  - If any issues arise, ask the user for guidance before proceeding
  - **Success criteria**: All tests pass, QR modal appears bright in fullscreen, no visual regressions
