# Bugfix Requirements Document

## Introduction

This bugfix addresses an issue in the QR attendance modal's fullscreen mode where the student list (`#qrStudentList`) briefly fills the available vertical space correctly, but then reverts to a fixed height (~320px) after 1-2 seconds. This causes the list to require scrolling even when there's sufficient vertical space available in fullscreen mode. The issue occurs when the list is refreshed via polling (every 3 seconds) due to `renderQRStudentList()` replacing the element's innerHTML and the inline style `max-height:320px` being reapplied from the initial modal HTML.

## Bug Analysis

### Current Behavior (Defect)

1.1 WHEN the user enters fullscreen mode in the QR attendance modal AND the student list polling refresh occurs (every 3 seconds) THEN the system applies the inline style `max-height:320px` from the initial modal HTML template, overriding the fullscreen flex layout styles

1.2 WHEN `renderQRStudentList()` replaces `#qrStudentList` innerHTML AND fullscreen mode is active THEN the system loses the applied fullscreen flex styles (`flex: 1 1 auto !important`, `max-height: none !important`) because the existing `reapplyFullscreenStylesIfNeeded()` timing is insufficient

1.3 WHEN the student list is in fullscreen mode AND a refresh occurs THEN the system briefly shows correct full-height layout before reverting to 320px height within 1-2 seconds

### Expected Behavior (Correct)

2.1 WHEN the user enters fullscreen mode in the QR attendance modal AND the student list polling refresh occurs THEN the system SHALL maintain `#qrStudentList` at full flex height (`flex: 1 1 auto`, `max-height: none`) without reverting to the 320px constraint

2.2 WHEN `renderQRStudentList()` replaces the innerHTML of `#qrStudentList` AND fullscreen mode is active THEN the system SHALL reapply fullscreen styles immediately and persistently to ensure the list fills available container height

2.3 WHEN the student list is in fullscreen mode THEN the system SHALL display the list filling all available vertical space in the container continuously without temporary reversion to fixed height

### Unchanged Behavior (Regression Prevention)

3.1 WHEN the QR attendance modal is NOT in fullscreen mode AND the student list refreshes THEN the system SHALL CONTINUE TO apply the default `max-height: 320px` style to `#qrStudentList`

3.2 WHEN the user toggles between fullscreen and normal mode THEN the system SHALL CONTINUE TO correctly switch between fullscreen flex layout and normal fixed-height layout

3.3 WHEN students scan QR codes and the list updates THEN the system SHALL CONTINUE TO display new students correctly with proper styling in both normal and fullscreen modes

3.4 WHEN the user clicks "Show Missing" filter button THEN the system SHALL CONTINUE TO render the filtered student list correctly with proper height behavior in both modes

3.5 WHEN the QR code refreshes every 15 seconds THEN the system SHALL CONTINUE TO operate without affecting the student list height behavior
