# Bugfix Requirements Document

## Introduction

The QR attendance modal exhibits a visual regression when entering fullscreen mode. The bright, vibrant glassmorphism appearance that is correctly displayed in normal modal mode becomes grey and dull when the modal transitions to fullscreen. This affects the user experience by making the interface appear washed out and inconsistent with other fullscreen modals in the application (specifically the schedule builder modal, which maintains correct appearance in fullscreen mode).

The bug impacts the visual consistency of the light theme across the application and degrades the perceived quality of the attendance feature when used in fullscreen mode.

## Bug Analysis

### Current Behavior (Defect)

1.1 WHEN the QR attendance modal enters fullscreen mode THEN the entire modal interface becomes grey and dull instead of maintaining vibrant glassmorphism appearance

1.2 WHEN the QR attendance modal is displayed in fullscreen mode THEN the glassmorphism cards (QR section and student list section) lose their enhanced saturation and brightness effect

1.3 WHEN the QR attendance modal is displayed in fullscreen mode THEN the semi-transparent surfaces appear washed out instead of bright and vibrant

### Expected Behavior (Correct)

2.1 WHEN the QR attendance modal enters fullscreen mode THEN the system SHALL maintain the same bright, vibrant glassmorphism appearance as displayed in normal modal mode

2.2 WHEN the QR attendance modal is displayed in fullscreen mode THEN the system SHALL apply the backdrop-filter effect (blur(48px) saturate(180%) brightness(1.05)) to maintain visual vibrancy

2.3 WHEN the QR attendance modal is displayed in fullscreen mode THEN the system SHALL render semi-transparent surfaces with the same brightness and saturation as the schedule builder modal in fullscreen mode

### Unchanged Behavior (Regression Prevention)

3.1 WHEN the QR attendance modal is displayed in normal (non-fullscreen) mode THEN the system SHALL CONTINUE TO display the bright, vibrant glassmorphism appearance correctly

3.2 WHEN the user toggles between normal and fullscreen mode THEN the system SHALL CONTINUE TO maintain smooth transitions without visual artifacts

3.3 WHEN the schedule builder modal is displayed in fullscreen mode THEN the system SHALL CONTINUE TO display its bright, vibrant glassmorphism appearance correctly

3.4 WHEN other modals in the application are displayed THEN the system SHALL CONTINUE TO render their glassmorphism effects correctly according to their respective styling
