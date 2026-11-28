# Bugfix Requirements Document

## Introduction

On mobile devices, the time column in schedule tables overlaps with day column content during horizontal scrolling instead of maintaining sticky positioning on the left. This creates a visual issue where day content (e.g., Tuesday's schedule) appears underneath the time column when users scroll to view other days (e.g., Wednesday). This affects four pages: Availability, Attendance, Student Schedule, and Teacher Schedule. The Schedule Builder page currently implements the correct behavior and serves as the reference for the expected implementation.

## Bug Analysis

### Current Behavior (Defect)

1.1 WHEN a user views availability.php on a mobile device and scrolls horizontally THEN the time column overlaps with day column content instead of staying fixed on the left

1.2 WHEN a user views attendance.php on a mobile device and scrolls horizontally THEN the time column overlaps with day column content instead of staying fixed on the left

1.3 WHEN a user views students.php schedule on a mobile device and scrolls horizontally THEN the time column overlaps with day column content instead of staying fixed on the left

1.4 WHEN a user views doctor.php schedule on a mobile device and scrolls horizontally THEN the time column overlaps with day column content instead of staying fixed on the left

### Expected Behavior (Correct)

2.1 WHEN a user views availability.php on a mobile device and scrolls horizontally THEN the time column SHALL remain fixed on the left without overlapping day column content

2.2 WHEN a user views attendance.php on a mobile device and scrolls horizontally THEN the time column SHALL remain fixed on the left without overlapping day column content

2.3 WHEN a user views students.php schedule on a mobile device and scrolls horizontally THEN the time column SHALL remain fixed on the left without overlapping day column content

2.4 WHEN a user views doctor.php schedule on a mobile device and scrolls horizontally THEN the time column SHALL remain fixed on the left without overlapping day column content

### Unchanged Behavior (Regression Prevention)

3.1 WHEN a user views schedule_builder.php on a mobile device and scrolls horizontally THEN the system SHALL CONTINUE TO keep the time column fixed on the left without overlapping content

3.2 WHEN a user views any schedule table on a desktop device THEN the system SHALL CONTINUE TO display the schedule layout correctly

3.3 WHEN a user views schedule tables on mobile devices THEN the system SHALL CONTINUE TO allow horizontal scrolling through day columns

3.4 WHEN a user interacts with schedule table functionality (clicking, selecting time slots, viewing schedule data) THEN the system SHALL CONTINUE TO function correctly on all affected pages

---

## Bug Condition Derivation

**Bug Condition Function** - Identifies inputs that trigger the bug:
```pascal
FUNCTION isBugCondition(X)
  INPUT: X of type PageView where
    X.page ∈ {availability.php, attendance.php, students.php, doctor.php}
    X.device = mobile
    X.action = horizontal_scroll
  OUTPUT: boolean
  
  RETURN (X.page ∈ {availability.php, attendance.php, students.php, doctor.php}) 
         AND (X.device = mobile) 
         AND (X.action = horizontal_scroll)
END FUNCTION
```

**Property Specification** - Defines correct behavior for buggy inputs:
```pascal
// Property: Fix Checking - Time Column Sticky Positioning
FOR ALL X WHERE isBugCondition(X) DO
  result ← renderScheduleTable'(X)
  ASSERT result.timeColumn.position = "sticky-left" 
         AND result.timeColumn.overlaps = false
         AND result.dayColumns.scrollable = true
END FOR
```

**Key Definitions:**
- **F**: The original (unfixed) CSS - css/style.css without page-specific mobile sticky overrides
- **F'**: The fixed CSS - css/style.css with page-specific mobile sticky overrides added for all four affected pages

**Preservation Goal** - Expressed in structured pseudocode:
```pascal
// Property: Preservation Checking
FOR ALL X WHERE NOT isBugCondition(X) DO
  ASSERT F(X) = F'(X)
END FOR
```

This ensures that:
- Schedule Builder's working behavior is preserved
- Desktop layouts remain unchanged
- All other page functionality continues to work correctly
