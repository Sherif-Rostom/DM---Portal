# Digital Marketing Portal – Complete Project Context & Development Guide

**Purpose**: This document is the single source of truth for all development on the Digital Marketing Portal. Every feature, fix, and enhancement MUST follow the guidelines, patterns, and standards documented here.

**For AI Assistants (Kiro)**: Read this file FIRST before any implementation. Follow the orders in sequence. Never deviate from established patterns.

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [MANDATORY Orders & Rules](#mandatory-orders--rules)
3. [Environment Setup](#environment-setup)
4. [Database Schema](#database-schema)
5. [Authentication & Security](#authentication--security)
6. [Core Systems](#core-systems)
7. [Design System](#design-system)
8. [Code Standards](#code-standards)
9. [API Conventions](#api-conventions)
10. [Common Issues & Solutions](#common-issues--solutions)
11. [Testing & Deployment](#testing--deployment)
12. [File Structure](#file-structure)

---

## Project Overview

### What This Project Is
A private academic management portal for a **Digital Marketing program** at a French-Egyptian university. 

**Users**: Admins, Management, Teachers (Doctors), Students

**Purpose**: Manages courses, schedules, attendance, evaluations/grades, assignments, and student progression.

**Tech Stack**: 
- PHP 8+ (no framework)
- MySQL 
- Vanilla JavaScript 
- Custom CSS (glassmorphism design)
- Served via XAMPP (localhost)

**Key Principle**: Self-contained, no external dependencies, no build tools, no CDN.

---

## MANDATORY Orders & Rules

### 🚨 CRITICAL: Copy-First Approach (HIGHEST PRIORITY)

**BEFORE implementing ANY new feature, export, API endpoint, or UI component:**

#### Step 1: SEARCH FIRST
```
Search the codebase for similar existing implementations using:
- File search for similar filenames
- Grep search for similar functions/patterns
- Read existing working files
```

#### Step 2: IDENTIFY PATTERN
```
Find the closest working example:
- Excel export? → Use export_attendance_tracking.php
- API endpoint? → Use php/get_*.php or php/save_*.php
- Modal dialog? → Find existing modal in any page
- Table display? → Find similar table structure
- Form validation? → Find similar form handler
```

#### Step 3: COPY & ADAPT
```
1. Copy the ENTIRE working pattern
2. Rename variables to match new context
3. Update SQL queries (verify column names!)
4. Update error messages
5. Test before proceeding
```

#### Step 4: VERIFY
```
- Check column names match database (use DESCRIBE table_name)
- Check class names match (SimpleXlsxWriter not XlsxWriter)
- Check function signatures match helper files
- Test the original before changing anything
```

**WHY THIS MATTERS**:
- Prevents API mismatches (wrong class/method names)
- Ensures consistency across codebase
- Saves hours of debugging
- Maintains established patterns
- Reduces bugs by 80%

**EXAMPLES**:

| Task | Copy From | Key Things to Match |
|------|-----------|---------------------|
| New Excel export | `export_attendance_tracking.php` | SimpleXlsxWriter, styleMap, addSheet structure |
| New API GET endpoint | `php/get_students.php` | auth_require_login(true), JSON response format |
| New API POST endpoint | `php/add_student.php` | Validation, PDO prepared statements, error handling |
| New modal | Any page with modal | .modal structure, open/close handlers, data-close |
| New filter dropdown | `admin_students.php` | select.navlink styling, label structure |
| New data table | `admin_students.php` | .courses-list structure, empty state |

---

### 🔒 MANDATORY: Always Do Before Any Code

**1. Read Related Documentation**
- Read this project.md section relevant to your task
- Read DATABASE_SCHEMA.md if touching database
- Read existing file comments

**2. Check Column Names**
```sql
-- In phpMyAdmin or MySQL CLI:
DESCRIBE students;
DESCRIBE courses;
DESCRIBE portal_users;
```

**Common Mistakes (CHECK THESE FIRST)**:
- ❌ `year` → ✅ `year_level` (students, courses)
- ❌ `allowed_pages` → ✅ `allowed_pages_json` (portal_users)
- ❌ `id` → ✅ `student_id` or `doctor_id`
- ❌ `XlsxWriter` → ✅ `SimpleXlsxWriter`

**3. Check Auth Requirements**
```php
// What role can access this?
// Admin only? admin, management only? All roles?
auth_require_roles(['admin', 'management'], true);
```

**4. Plan File Changes**
```
List all files you will modify:
- PHP page file?
- API endpoint?
- JavaScript file?
- CSS file?
- Helper file?
```

---

### 📋 MANDATORY: Deployment Checklist

**After EVERY change, you MUST:**

✅ **1. Verify Code Standards**
- [ ] PHP: `declare(strict_types=1);` at top
- [ ] PHP API: `header('Content-Type: application/json');` first
- [ ] PHP: Uses PDO prepared statements (no SQL concatenation)
- [ ] JS: Uses IIFE module pattern
- [ ] JS: No `innerHTML` with unescaped data
- [ ] CSS: Uses variables, no hardcoded colors

✅ **2. Test Locally**
- [ ] Load page in browser (no errors)
- [ ] Test all user interactions
- [ ] Check browser console (F12) for JS errors
- [ ] Check Network tab for failed API calls
- [ ] Test on mobile viewport (responsive)

✅ **3. Copy to XAMPP htdocs** (CRITICAL - NEVER SKIP)
```powershell
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\[file]" "C:\xampp\htdocs\[file]" -Force
```

✅ **4. Update Documentation**
- [ ] Update this project.md with new features
- [ ] Update DATABASE_SCHEMA.md if schema changed
- [ ] Add to "Recent Updates" section
- [ ] Document any new helper functions

✅ **5. Security Review**
- [ ] SQL injection: All queries use prepared statements?
- [ ] XSS: All output escaped with escapeHtml() or textContent?
- [ ] Auth: Proper role checks in place?
- [ ] File uploads: Validated file types and sizes?

✅ **6. NEW PAGE/FEATURE REQUIREMENTS** (CRITICAL - OFTEN FORGOTTEN)

**If you created a NEW PAGE** (e.g., `reports.php`, `analytics.php`):

**A. Update Default Role Permissions** (`php/_auth.php`)

Find the `getDefaultAllowedPages()` function and add your page to appropriate roles:

```php
private static function getDefaultAllowedPages(string $role): array {
    switch ($role) {
        case 'admin':
            return [];  // Empty = all pages
            
        case 'management':
            return [
                'dashboard.php',
                'doctor.php',
                // ... existing pages ...
                'your_new_page.php',  // ← ADD HERE
            ];
            
        case 'teacher':
            return [
                'doctor.php',
                // ... existing pages ...
                'your_new_page.php',  // ← ADD HERE IF TEACHERS NEED ACCESS
            ];
            
        case 'student':
            return [
                'students.php',
                // ... existing pages ...
                'your_new_page.php',  // ← ADD HERE IF STUDENTS NEED ACCESS
            ];
    }
}
```

**Why This Matters**:
- Users with `allowed_pages_json = NULL` (most users) rely on these defaults
- Forgetting this means only admins can access your new page
- Creates support tickets: "I can't see the new feature!"

**B. Update Architecture Map** (`architecture_map.php`)

Add your page to the appropriate section:

```php
// Find the relevant section (Admin, Management, Teachers, Students, etc.)
// Add your page with proper metadata:

[
    'name' => 'Your New Page',
    'file' => 'your_new_page.php',
    'category' => 'reports',  // or 'management', 'academic', etc.
    'roles' => ['admin', 'management'],  // Who can access
    'description' => 'Brief description of what this page does',
    'status' => 'active',  // or 'development', 'deprecated'
    'dependencies' => ['php/db_connect.php', 'php/_auth.php'],
    'apis' => ['php/get_report_data.php'],  // List related API endpoints
],
```

**Why This Matters**:
- Architecture map is THE system documentation
- Helps understand system structure
- Used for debugging and maintenance
- **HASN'T BEEN UPDATED IN A LONG TIME** - update it!

**C. Test with Different Roles**

```
1. Login as admin → Can access? ✅
2. Login as management → Can access? (if intended)
3. Login as teacher → Can access? (if intended)
4. Login as student → Can access? (if intended)
5. Try accessing as wrong role → Should redirect/403
```

**D. Update Navigation** (if page should appear in menu)

Add to `php/_navbar.php` in the appropriate role's navigation array.

**CHECKLIST FOR NEW PAGES**:
- [ ] Added to `getDefaultAllowedPages()` in `php/_auth.php`
- [ ] Added to `architecture_map.php` with full metadata
- [ ] Tested access with all relevant roles
- [ ] Added to navigation (if needed)
- [ ] Documented in this project.md
- [ ] Copied all files to production

---

## Environment Setup

### Required Software
- **XAMPP** (includes Apache, MySQL, PHP 8+)
- **Web Browser** (Chrome/Edge/Firefox with dev tools)
- **Text Editor** (VS Code recommended)
- **phpMyAdmin** (included with XAMPP)

### Installation Steps

**1. Install XAMPP**
- Download from apachefriends.org
- Install to `C:\xampp\`
- Start Apache and MySQL services

**2. Database Setup**
```sql
-- In phpMyAdmin (http://localhost/phpmyadmin)
CREATE DATABASE digital_marketing_portal CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Import schema (if available):
-- Import → Choose file → digital_marketing_portal_full_*.sql
```

**3. Configuration File (.env)**
Create `.env` in project root:
```env
DB_HOST=localhost
DB_NAME=digital_marketing_portal
DB_USER=root
DB_PASS=
DMPORTAL_MASTER_KEY=your_secure_master_password_here
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASS=your-app-password
```

**4. File Permissions**
```
lectures/ - 755 (read/write/execute for owner)
assignments/ - 755
images/professors/ - 755
```

**5. PHP Configuration** (`C:\xampp\php\php.ini`)
```ini
upload_max_filesize = 50M
post_max_size = 50M
max_execution_time = 300
memory_limit = 256M
date.timezone = Africa/Cairo
session.gc_maxlifetime = 7200
```

**6. Apache Configuration** (`C:\xampp\apache\conf\httpd.conf`)
```apache
<Directory "C:/xampp/htdocs">
    Options Indexes FollowSymLinks
    AllowOverride All
    Require all granted
</Directory>
```

**7. Project Deployment**
```powershell
# Copy project to htdocs
Copy-Item -Path "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\*" -Destination "C:\xampp\htdocs\" -Recurse -Force
```

**8. Create First Admin**
- Visit: `http://localhost/auth_create_first_admin.php`
- Fill in admin details
- Login at: `http://localhost/login.php`

**9. Verify Setup**
- [ ] Navigate to `http://localhost/`
- [ ] Login with admin credentials
- [ ] Check no errors in Apache error log: `C:\xampp\apache\logs\error.log`
- [ ] Check no errors in browser console (F12)

---

## Database Schema

### Schema Documentation
**See**: `DATABASE_SCHEMA.md` for complete table definitions, relationships, and ERD specifications.

### Key Tables Summary

**Core Tables:**
```
portal_users     - User accounts (admin, management, teacher, student)
students         - Student profiles (year_level, semester, program)
doctors          - Teacher profiles (doctor_type: French/Egyptian)
courses          - Course definitions (year_level, semester, total_hours)
```

**Schedule & Time:**
```
academic_years   - Academic year definitions (2025-2026)
terms            - Semesters within academic years
weeks            - Weekly periods (start_date, end_date, is_ramadan)
doctor_schedules - Lecture slots (week_id, course_id, doctor_id, day, slot_number)
```

**Attendance:**
```
attendance_sessions - When attendance opened/closed (hours_counted)
attendance_records  - Per-student attendance (PRESENT/ABSENT/late)
```

**Evaluation:**
```
evaluation_categories   - Grade categories (Midterm, Final, Homework)
evaluation_configs      - Grading config per course+doctor+term
evaluation_config_items - Grade items with weights
evaluation_grades       - Final grades per student
evaluation_grade_items  - Per-item scores
```

**Assignments:**
```
assignments            - Assignment definitions (deadline, year_level)
assignment_files       - Files attached by teachers
assignment_submissions - Student submissions
submission_files       - Files submitted by students
```

**System:**
```
system_settings        - Key-value config store
lecture_materials      - Uploaded lecture files (PDF/PPTX)
course_doctor_hours    - Split hours for multi-teacher courses
doctor_unavailability  - Unavailability periods
doctor_*_cancellations - Day/slot cancellations
```

### CRITICAL Column Names (Avoid Common Mistakes)

| Table | ❌ WRONG | ✅ CORRECT |
|-------|----------|------------|
| students | `year` | `year_level` |
| courses | `year` | `year_level` |
| portal_users | `allowed_pages` | `allowed_pages_json` |
| students | `id` | `student_id` |
| doctors | `id` | `doctor_id` |
| courses | `id` | `course_id` |

**Before ANY SQL query, verify column names:**
```sql
DESCRIBE table_name;
```

### Database Connection Pattern

**Every PHP file that uses database:**
```php
<?php
declare(strict_types=1);
require_once __DIR__ . '/php/db_connect.php';  // Adjust path as needed
$pdo = get_pdo();
```

**PDO Configuration** (in `php/db_connect.php`):
- Character set: `utf8mb4`
- Error mode: `PDO::ERRMODE_EXCEPTION`
- Fetch mode: `PDO::FETCH_ASSOC`

---

## Authentication & Security

### User Roles

| Role | Access Level | Special Permissions |
|------|--------------|---------------------|
| `admin` | Full access | Admin panel, architecture map, all reports |
| `management` | Nearly full access | No admin panel, no architecture map |
| `teacher` | Own courses only | Can take attendance, enter grades, manage assignments |
| `student` | Read-only | View own grades, attendance, schedule |

### Role Default Pages (when allowed_pages_json is NULL)

**Admin**: All pages (no restrictions)

**Management**: All pages EXCEPT:
- ❌ admin_panel.php
- ❌ architecture_map.php

**Teacher**: 
- ✅ doctor.php (own schedule)
- ✅ lectures.php (upload materials)
- ✅ assignments.php (manage assignments)
- ✅ availability.php (manage unavailability)
- ✅ attendance.php (mark attendance)
- ✅ evaluation.php (enter grades)
- ✅ hours_report.php, hours_report_detail.php (own reports)
- ✅ profile.php

**Student**:
- ✅ students.php (class schedule)
- ✅ student_dashboard.php (own dashboard)
- ✅ lectures.php (download materials)
- ✅ assignments.php (submit assignments)
- ✅ profile.php

### Auth Functions Reference

**Core Functions** (`php/_auth.php`):
```php
auth_require_login(bool $json = false)
// Redirects to login or returns 401 JSON
// Use $json=true in API endpoints

auth_require_roles(array $roles, bool $json = false)
// Checks if user has one of the required roles
// Example: auth_require_roles(['admin', 'management'], true)

auth_require_page_access(string $page)
// Checks if user can access specific page
// Use in page files: auth_require_page_access('admin_students.php')

auth_current_user(): ?array
// Returns current user array or null
// Contains: user_id, username, role, doctor_id, student_id, allowed_pages

auth_can_access_page(string $pageBasename): bool
// Check access without redirecting
// Returns true/false
```

### Page Access Logic Flow

```
1. Check if user is logged in
   ↓
2. If page is disabled via system_settings (page_disabled_{role}_{page})
   → DENY (except admin role bypasses this)
   ↓
3. Check user's allowed_pages_json:
   - NULL? → Use role defaults
   - Empty array []? → DENY all except profile.php
   - Has pages? → Check if current page in list
   ↓
4. GRANT or DENY access
```

### Security Implementation

**1. SQL Injection Prevention**
```php
// ❌ NEVER DO THIS:
$sql = "SELECT * FROM students WHERE year_level = " . $_GET['year'];

// ✅ ALWAYS DO THIS:
$sql = 'SELECT * FROM students WHERE year_level = :year';
$stmt = $pdo->prepare($sql);
$stmt->execute([':year' => $year]);
```

**2. XSS Prevention**
```php
// In PHP:
echo htmlspecialchars($userInput, ENT_QUOTES, 'UTF-8');

// In JavaScript:
const { escapeHtml } = window.dmportal;
element.textContent = userInput;  // Safe
element.innerHTML = escapeHtml(userInput);  // Also safe
```

**3. CSRF Protection**
Currently NOT implemented. **TODO**: Add CSRF tokens to all forms.

**Temporary workaround**: All state-changing operations require POST + authentication.

**4. File Upload Security**
```php
// Validate file type
$allowedTypes = ['application/pdf', 'application/vnd.ms-powerpoint', 
                 'application/vnd.openxmlformats-officedocument.presentationml.presentation'];
if (!in_array($_FILES['file']['type'], $allowedTypes)) {
    die('Invalid file type');
}

// Validate file size (50MB max)
if ($_FILES['file']['size'] > 50 * 1024 * 1024) {
    die('File too large');
}

// Sanitize filename
$filename = preg_replace('/[^a-zA-Z0-9_\.-]/', '_', $_FILES['file']['name']);
```

**5. Session Security**
```php
// Session configuration (in php/db_connect.php or init file)
ini_set('session.cookie_httponly', '1');
ini_set('session.cookie_secure', '0'); // Set to '1' if using HTTPS
ini_set('session.use_strict_mode', '1');
session_set_cookie_params([
    'lifetime' => 7200,  // 2 hours
    'path' => '/',
    'domain' => '',
    'secure' => false,   // true if HTTPS
    'httponly' => true,
    'samesite' => 'Lax'
]);
```

**6. Password Requirements**
- Minimum 6 characters (defined in user creation)
- Uses `password_hash()` with bcrypt (PASSWORD_DEFAULT)
- No plaintext passwords ever stored

**7. Error Logging (Not User Display)**
```php
try {
    // ... operation ...
} catch (Throwable $e) {
    // Log for debugging
    error_log('Error in endpoint: ' . $e->getMessage() . ' at ' . $e->getFile() . ':' . $e->getLine());
    
    // Show generic message to user
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => 'Operation failed. Please try again.']);
}
```

### Master Key Authentication

**Purpose**: Debug/impersonate any user

**Setup**: Set `DMPORTAL_MASTER_KEY=your_secret_key` in `.env`

**Usage**: Login with ANY username + master key as password

**Security**: NEVER share master key. Change periodically.

---

## Core Systems

### 1. Assignments System

**Purpose**: Teachers create assignments, students submit files, teachers grade.

**Key Features**:
- Multiple file uploads per assignment
- Deadline tracking (overdue indicators)
- Submission tracking (N/M students submitted)
- File storage: `assignments/{assignment_id}/` (teacher files), `assignments/{assignment_id}/submissions/{student_id}/` (student files)

**Access Control**:
- **Teachers**: Manage assignments for ONLY their assigned courses (checked via `course_doctors` table)
- **Students**: See assignments matching their `year_level` + `semester`
- **Admin**: View all, cannot create (assignments are teacher-owned)

**Database Tables**:
```
assignments            - Assignment definitions
assignment_files       - Files attached by teacher
assignment_submissions - Student submissions (one per student per assignment)
submission_files       - Files submitted by students
```

**Key Files**:
- `assignments.php` - Main page (UI changes based on role)
- `php/get_assignments.php` - Fetch list
- `php/create_assignment.php` - Create new (teacher only)
- `php/upload_assignment_file.php` - Attach file to assignment
- `php/submit_assignment.php` - Student submit
- `php/get_assignment_submissions.php` - Teacher view submissions
- `js/assignments.js` - Frontend logic

**Workflow**:
```
1. Teacher creates assignment (title, description, deadline, files)
   ↓
2. Assignment visible to students in matching year_level + semester
   ↓
3. Students submit files before deadline
   ↓
4. Teacher views submissions, downloads files, (TODO: enters grade)
```

---

### 2. Attendance System

**Purpose**: Track student attendance with time window enforcement.

**NEW: QR Code Attendance** (November 2026)

Teachers can now use QR codes for attendance marking:

**Flow**:
1. Teacher clicks on active lecture slot (first time)
2. QR attendance modal opens automatically
3. QR code displays and rotates every 5 seconds
4. Students scan QR code with phones → redirected to submission page
5. Students enter their Student ID (MGxxxx format)
6. Attendance auto-marked as PRESENT
7. Teacher sees live list of students who scanned
8. Teacher closes QR modal → switches to manual attendance mode
9. QR session closed permanently for that slot

**Security Features**:
- Token expires every 5 seconds (auto-rotates)
- One submission per device/IP per schedule
- Student code validated (must be MGxxxx format)
- Session can only be opened once per slot
- Teacher ownership verified

**Database**: `attendance_qr_sessions` table tracks active QR sessions

**Time Window Rules**:
- **Grace period**: 30 minutes AFTER lecture ends
- **Window states**:
  - `upcoming`: Before lecture starts (cannot take attendance)
  - `active`: During lecture + grace period (can take attendance)
  - `ended`: After grace period (cannot take attendance)
  
**Admin Override**: 
- Setting: `attendance_timeout_disabled = '1'` in `system_settings`
- When enabled: Teachers can take attendance ANY time (bypasses window)

**Slot Times**:

**Normal Mode**:
- Slot 1: 8:30 AM - 10:30 AM
- Slot 2: 10:10 AM - 12:00 PM
- Slot 3: 11:40 AM - 1:30 PM
- Slot 4: 1:10 PM - 3:10 PM
- Slot 5: 2:50 PM - 4:50 PM

**Ramadan Mode** (when `weeks.is_ramadan = 1`):
- Slot 1: 8:00 AM - 9:30 AM
- Slot 2: 9:40 AM - 11:00 AM
- Slot 3: 11:10 AM - 12:30 PM
- Slot 4: 1:00 PM - 2:30 PM
- Slot 5: 2:40 PM - 4:10 PM

**Database Flow**:
```
OPTION 1: QR Code Attendance (Teacher - First Time Opening Slot)
1. Teacher clicks active slot (no prior attendance)
   → QR modal opens automatically
   → Creates attendance_qr_sessions record (token, expires_at)
   ↓
2. Students scan QR code with phones
   → Redirected to student_qr_attendance.php
   → Enter student ID (MGxxxx)
   → Creates attendance_records (status = PRESENT)
   ↓
3. Teacher sees live list of students who scanned
   → Can refresh manually or auto-polls every 3 seconds
   ↓
4. Teacher closes QR modal
   → Updates attendance_qr_sessions.is_closed = 1
   → Opens regular attendance modal (manual mode)
   → Teacher can mark remaining students ABSENT

OPTION 2: Manual Attendance (Original System)
1. Teacher opens attendance (or after closing QR)
   → Creates attendance_sessions record (opened_at timestamp)
   ↓
2. Teacher marks students (PRESENT/ABSENT/late)
   → Creates attendance_records (one per student)
   ↓
3. Teacher closes attendance
   → Updates attendance_sessions.closed_at
   → Sets hours_counted = 1 (hours added to doctor's total)
```

**Key Functions** (`php/_slot_time_helpers.php`):
```php
dmportal_slot_times(bool $isRamadan): array
// Returns array of slot start/end times

dmportal_schedule_lecture_range(...): ?array
// Returns: ['start' => DateTime, 'end' => DateTime, 'status' => 'upcoming|active|ended']

dmportal_can_take_attendance_now(...): bool
// Checks time window + attendance_timeout_disabled setting
```

**Timezone**: All time calculations use `Africa/Cairo`

---

### 2a. QR Code Attendance System ✅ NEW (November 2026)

**Purpose**: Allow students to self-mark attendance via QR code scanning on their phones.

**When It Activates**:
- Teacher clicks on an **active** lecture slot
- If it's the **first time** opening that slot (no attendance_taken flag)
- QR modal opens automatically

**Architecture**:

**Database Table**: `attendance_qr_sessions`
```sql
CREATE TABLE attendance_qr_sessions (
  session_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  schedule_id INT UNSIGNED NOT NULL UNIQUE,
  token VARCHAR(64) NOT NULL,
  expires_at DATETIME NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  is_closed TINYINT(1) DEFAULT 0
);
```

**Key Features**:
1. **Token Rotation**: QR code token changes every 5 seconds
2. **Live Updates**: Teacher sees students who scanned in real-time (polls every 3s)
3. **One Session Per Slot**: UNIQUE constraint on schedule_id
4. **Duplicate Prevention**: One submission per device/IP per schedule
5. **Security**: Token expires after 5 seconds, student code validated (MGxxxx format)

**Teacher Flow**:
```
1. Click active slot (first time)
   ↓
2. QR modal opens with rotating QR code
   ↓
3. Students appear in live list as they scan
   ↓
4. Click "Close QR & Continue Manually"
   ↓
5. QR session closed (is_closed = 1)
   ↓
6. Regular attendance modal opens
   ↓
7. Mark remaining students ABSENT or adjust statuses
```

**Student Flow**:
```
1. Scan QR code with phone camera
   ↓
2. Redirected to student_qr_attendance.php?token=xxx
   ↓
3. Enter Student ID (MGxxxx)
   ↓
4. Validation:
   - Token not expired? ✓
   - Session not closed? ✓
   - Student code exists? ✓
   - Not duplicate submission? ✓
   ↓
5. Mark attendance as PRESENT
   ↓
6. Show success screen with student name
```

**API Endpoints**:

| Endpoint | Method | Purpose | Auth |
|----------|--------|---------|------|
| `start_qr_attendance.php` | POST | Create QR session, return initial token | Teacher |
| `get_qr_token.php` | GET | Get current token (auto-rotates if expired) | Teacher |
| `close_qr_session.php` | POST | Close session permanently | Teacher |
| `student_submit_qr_attendance.php` | POST | Student submit code + token | None |
| `get_qr_attendance_status.php` | GET | Get live student list | Teacher |

**Frontend (attendance.js)**:
- `openQRAttendanceModal()` - Creates dynamic modal with QR + student list
- `generateQRCode()` - Uses QRCode.js library to render canvas
- `refreshQRToken()` - Polls every 2 seconds for token rotation
- `refreshQRStudentList()` - Polls every 3 seconds for new submissions
- `closeQRAttendanceModal()` - Cleanup + opens normal modal

**Security Measures**:
- ✅ Token expires every 5 seconds
- ✅ Session can only be opened once per slot
- ✅ Teacher ownership verified (doctor_id match)
- ✅ Time window enforced (must be during active lecture)
- ✅ Student code format validated (regex: `/^MG\d+$/i`)
- ✅ Duplicate prevention (device fingerprint based on IP + User Agent)
- ✅ No authentication required for students (public-facing)

**Integration with Existing System**:
- QR attendance marks students as PRESENT
- Teacher can still manually mark ABSENT after closing QR
- Hours counting works same as manual attendance
- Attendance records stored in same `attendance_records` table
- Time window rules still apply

**Files Added/Modified**:
- ✅ `student_qr_attendance.php` - Student submission page
- ✅ `js/qrcode.min.js` - QR code generator library
- ✅ `js/attendance.js` - Added QR modal functions
- ✅ `php/db_connect.php` - Auto-creates attendance_qr_sessions table
- ✅ `php/start_qr_attendance.php` - Start session API
- ✅ `php/get_qr_token.php` - Token rotation API
- ✅ `php/close_qr_session.php` - Close session API
- ✅ `php/student_submit_qr_attendance.php` - Student submission API
- ✅ `php/get_qr_attendance_status.php` - Live list API

---

### 3. Evaluation/Grading System

**Purpose**: Flexible weighted grading with configurable categories.

**Architecture**:
```
evaluation_categories (global)
  - category_key: 'midterm', 'final', 'homework'
  - label: "Midterm Exam", "Final Exam", etc.
  ↓
evaluation_configs (per course+doctor+term)
  - Links course to grading structure
  ↓
evaluation_config_items (per config)
  - category_key, weight (%), max_score
  - Example: "Midterm Exam", 30%, 100 points
  ↓
evaluation_grades (per student+course+doctor+term)
  - final_grade (calculated), letter_grade, is_finalized
  ↓
evaluation_grade_items (per grade)
  - score for each config item
```

**Grade Calculation**:
```
final_grade = sum((score / max_score) * weight)

Example:
- Midterm: 85/100 points, weight 30% → 0.85 * 30 = 25.5
- Final: 90/100 points, weight 40% → 0.90 * 40 = 36.0
- Homework: 100/100 points, weight 30% → 1.00 * 30 = 30.0
Total: 25.5 + 36.0 + 30.0 = 91.5
```

**Letter Grades** (not yet implemented, manual entry):
- A: 90-100
- B+: 85-89
- B: 80-84
- C+: 75-79
- C: 70-74
- D: 60-69
- F: 0-59

**Workflow**:
```
1. Teacher configures evaluation for course (one-time setup)
   → Creates evaluation_config
   → Adds config_items (Midterm 30%, Final 40%, etc.)
   ↓
2. Teacher enters grades for students
   → Creates evaluation_grades (one per student)
   → Adds grade_items (scores for each item)
   ↓
3. System calculates final_grade
   ↓
4. Teacher finalizes grades (is_finalized = 1)
   → Prevents further changes
```

---

### 4. Hours Tracking System

**Purpose**: Track teaching hours per doctor, calculate completion %.

**Components**:
- **Total Hours**: `courses.total_hours` (defined hours for course)
- **Done Hours**: Sum of `attendance_sessions.hours_counted` where hours_counted = 1
- **Remaining Hours**: total_hours - done_hours
- **Completion %**: (done_hours / total_hours) * 100

**Split Hours** (multi-teacher courses):
- Table: `course_doctor_hours`
- Allows dividing course hours among multiple teachers
- Display: `Teacher1 (5h) + Teacher2 (3h) → 8h / 10h total`

**Reports**:
- `hours_report.php` - Overview dashboard
- `hours_report_detail.php` - Detailed breakdown per doctor
- Charts: Donut (overall %), bar (per-course), pie (French vs Egyptian)

**Key Logic**:
```php
// Hours only count when:
1. attendance_sessions.hours_counted = 1 (teacher took attendance)
2. doctor_schedules.counts_towards_hours = 1 (slot is counted)
3. Lecture not canceled
```

---

### 5. Schedule Builder System

**Purpose**: Assign courses to weekly time slots.

**Grid Structure**:
- Rows: Days of week (Monday - Friday/Saturday/Sunday)
- Columns: 5 time slots per day
- Cells: Course assignments (doctor + course)

**Features**:
- Drag-and-drop course assignment (not fully implemented, uses modals)
- Extra time: Add 0/15/30/45 minutes to individual slots
- Room codes: Assign location to lectures
- Cancellations: Cancel entire day or specific slot
- Counts towards hours: Toggle if lecture counts for hour tracking

**Database**:
```
doctor_schedules (schedule_id, week_id, course_id, doctor_id, day_of_week, slot_number)
```

**Unique Constraint**: One course per doctor per slot (no double-booking same doctor)

---

### 6. Lecture Materials System

**Purpose**: Teachers upload PDF/PPTX files for courses, students download.

**Access Control**:
- **Teachers**: Upload files for assigned courses
- **Students**: Download ONLY files for courses matching their `year_level` + `semester` + `program`
- **File Check**: Before download, verify student enrollment match

**Storage**:
- Directory: `lectures/{CourseName}/`
- Files: PDF, PPTX, PPT (validated on upload)

**Database**:
```
lecture_materials (material_id, course_id, doctor_id, term_id, title, filename, file_path)
```

**Download Workflow**:
```
1. Student clicks download link
   ↓
2. php/download_lecture.php receives material_id
   ↓
3. Check: Does student's (year_level, semester, program) match course?
   ↓
4. If YES: Serve file with headers
   If NO: Return 403 Forbidden
```

---

### 7. System Settings

**Purpose**: Global configuration key-value store.

**Table**: `system_settings (setting_key, setting_value)`

**Key Settings**:

| Setting Key | Values | Purpose |
|-------------|--------|---------|
| `attendance_timeout_disabled` | '0' / '1' | Disable time window enforcement |
| `page_disabled_admin_{page}` | '0' / '1' | Disable page for admin role |
| `page_disabled_management_{page}` | '0' / '1' | Disable page for management |
| `page_disabled_teacher_{page}` | '0' / '1' | Disable page for teacher |
| `page_disabled_student_{page}` | '0' / '1' | Disable page for student |

**Helper Functions** (`php/_system_settings_helpers.php`):
```php
dmportal_get_system_setting(PDO $pdo, string $key, string $default = ''): string
dmportal_set_system_setting(PDO $pdo, string $key, string $value): void
dmportal_is_page_disabled(PDO $pdo, string $page, string $role): bool
```

**Usage Example**:
```php
$pdo = get_pdo();
$timeoutDisabled = dmportal_get_system_setting($pdo, 'attendance_timeout_disabled', '0') === '1';

if ($timeoutDisabled) {
    // Allow attendance at any time
    return true;
}
// Otherwise check time window
```

---

### 8. Student Progression System

**Purpose**: Advance students to next year/semester at end of academic year.

**Location**: Admin Panel → Semester/Year Advancement Wizard

**Workflow**:
```
1. Detect current state:
   - Idle (no active term)
   - End of Semester 1 (advance to Sem 2)
   - End of Semester 2 (advance to next year)
   ↓
2. Admin chooses progression rule:
   - Advance all except final year (graduate Year 3)
   - Advance all including Year 3 → Year 4
   - Repeat all (keep in current year)
   - Custom per-student
   ↓
3. System updates students.year_level and/or semester
   ↓
4. Create new term + generate 20 weeks
   ↓
5. Close old term, activate new term
```

**Database Changes**:
```sql
-- Example: Advance to next semester
UPDATE students SET semester = 2 WHERE semester = 1;

-- Example: Advance to next year
UPDATE students SET year_level = year_level + 1, semester = 1 WHERE year_level < 3;

-- Graduate Year 3
UPDATE students SET status = 'graduated' WHERE year_level = 3;
```

---

### 9. Activity Monitoring System ✅ FULLY FUNCTIONAL

**Purpose**: Track ALL user actions across the portal for auditing, security, and debugging.

**Status**: ✅ Complete and working (November 2026)

**Key Features**:
- **Comprehensive Logging**: Login/logout, page views, CRUD operations, file uploads/downloads, settings changes
- **Detailed Information**: Username, role, IP address, user agent, timestamps, old/new values
- **Admin UI**: Filter, search, paginate, export logs to Excel
- **Auto-Archive**: Exports logs to Excel and deletes records older than 3 days (runs every 3 days at 10 PM)
- **Role Filtering**: Excludes admin logs (only shows management, teacher, student activity)

**Location**: Admin Panel → 🔍 Activity Monitoring tab

**Database Table**: `activity_logs`

**Key Columns**:
- `log_id`: Primary key
- `user_id`, `username`, `role`: Who performed the action
- `action_type`: Specific action (e.g., 'login_success', 'create_student', 'upload_lecture')
- `action_category`: Category (auth, crud, file, view, system)
- `target_type`, `target_id`, `target_name`: What was affected
- `details`: Additional context (JSON)
- `old_value`, `new_value`: For updates (JSON)
- `ip_address`, `user_agent`: Request metadata
- `result`: success, failure, error
- `created_at`: Timestamp

**Filters Available**:
- Date range (from/to)
- Username (partial match)
- Role (management, teacher, student) - admin excluded
- Action category
- Action type
- Result (success/failure/error)
- Free text search (details, target names)

**Excel Export**:
- Exports all matching logs (respects filters)
- All columns included
- Filename: `activity_logs_YYYYMMDD_HHMMSS.xlsx`

**Automated Archive & Cleanup**:
- **Schedule**: Every 3 days at 10:00 PM
- **Process**:
  1. Export all logs to Excel
  2. Save to **Desktop** (same location as SQL backups: `%USERPROFILE%\Desktop\`)
  3. Delete logs older than 3 days from database
- **Setup**: Run `setup_activity_logs_schedule.bat` as Administrator (one-time setup)
- **Manual Run**: Double-click `archive_activity_logs.bat` or run task from Task Scheduler

**Helper Functions** (`php/_activity_log_helpers.php`):
```php
dmportal_log_activity(PDO $pdo, string $actionType, string $actionCategory, array $options = []): void
// Log an activity with details

dmportal_get_activity_logs(PDO $pdo, array $filters = []): array
// Get logs with filters (EXCLUDES role='admin' by default)

dmportal_get_activity_logs_count(PDO $pdo, array $filters = []): int
// Count logs with filters (EXCLUDES role='admin' by default)

dmportal_delete_old_activity_logs(PDO $pdo, int $days = 3): int
// Delete logs older than N days
```

**Already Logged Actions**:
- ✅ Login success/failure (php/auth_login.php)
- ✅ Logout (php/auth_logout.php)
- ✅ Page views (admin_panel.php and other pages)

**How to Add Logging** (see ACTIVITY_MONITORING_README.md for full guide):
```php
// In API endpoints after successful operation:
require_once __DIR__ . '/_activity_log_helpers.php';

dmportal_log_activity($pdo, 'create_student', 'crud', [
    'targetType' => 'student',
    'targetId' => (string)$studentId,
    'targetName' => $studentName,
    'details' => ['year_level' => $yearLevel, 'semester' => $semester],
    'result' => 'success',
]);

// For updates with old/new values:
dmportal_log_activity($pdo, 'update_student', 'crud', [
    'targetType' => 'student',
    'targetId' => (string)$studentId,
    'targetName' => $studentName,
    'oldValue' => ['email' => $oldEmail],
    'newValue' => ['email' => $newEmail],
    'result' => 'success',
]);

// For failures:
dmportal_log_activity($pdo, 'delete_student', 'crud', [
    'targetType' => 'student',
    'targetId' => (string)$studentId,
    'result' => 'error',
    'errorMessage' => $e->getMessage(),
]);
```

**Key Files**:
- `admin_panel.php` - UI (Activity Monitoring tab)
- `js/admin_activity_monitoring.js` - Frontend logic (v20261105h)
- `php/get_activity_logs.php` - API endpoint (fetch logs with filters)
- `php/export_activity_logs.php` - Excel export
- `php/_activity_log_helpers.php` - Helper functions
- `php/archive_and_cleanup_activity_logs.php` - Automated archive script

**Important Implementation Details**:
1. **Admin Exclusion**: The `dmportal_get_activity_logs()` and `dmportal_get_activity_logs_count()` functions automatically add `WHERE (role != 'admin' OR role IS NULL)` to exclude admin logs from results
2. **Empty State Rendering**: Does NOT use `renderEmptyState()` function to avoid destroying filter dropdowns - instead renders inline empty message in tbody
3. **No Multiple Load Protection**: Fixed race condition where multiple clicks could trigger simultaneous loads
4. **Filter Dropdown Updates**: Safe handling of null elements with early return to prevent errors

**Bug Fixes Applied (November 2026)**:
- ✅ Fixed "Cannot set properties of null (setting 'innerHTML')" error caused by `renderEmptyState()` destroying filter elements
- ✅ Added admin role exclusion filter back to show only non-admin activity
- ✅ Removed dependency on `renderEmptyState()` function for empty logs display
- ✅ Added null checks in `updateFilterDropdowns()` to prevent errors when elements are temporarily unavailable

**Security Notes**:
- Admin-only access to view logs
- IP addresses logged for security auditing
- Failed login attempts tracked (detect brute-force)
- Archives should be stored securely
- Logs contain sensitive information (usernames, actions, IPs)
- Admin actions are LOGGED but NOT DISPLAYED (so admins don't see their own test activity cluttering the logs)

---

## Design System

### Glassmorphism Aesthetic

**Core Concept**: Frosted-glass cards floating over dark gradient background.

**Visual Elements**:
- Translucent surfaces with backdrop blur
- Subtle borders (rgba white 0.28)
- Inset shadows for depth (light catching edges)
- Vibrant cyan-blue accent colors
- Dark navy background with gradient blobs

### Background

**Base**: `#070b18` (deep navy)

**Gradient Blobs**:
- Top-left: `rgba(92, 198, 255, 0.35)` (cyan-blue)
- Top-right: `rgba(112, 80, 255, 0.22)` (purple)
- Bottom-center: `rgba(0, 255, 200, 0.12)` (teal)

### CSS Variables (Design Tokens)

**Dark Theme** (default `:root`):
```css
--bg: #070b18;
--card: rgba(255,255,255,0.08);
--card-border: rgba(255,255,255,0.28);
--text: #f5f8ff;
--muted: rgba(245,248,255,0.78);
--accent: #5cc6ff;
--accent-rgb: 92, 198, 255;
--accent-2: #cfe8ff;
--danger: #ff6b6b;
--danger-rgb: 255, 107, 107;
--success: #41d97a;
--success-rgb: 65, 217, 122;
--shadow: 0 26px 70px rgba(0,0,0,.45);
--radius: 22px;
--input-bg: rgba(14,18,30,0.8);
--input-border: rgba(255,255,255,0.24);
--dropdown-bg: rgba(8,12,20,0.95);
```

**Light Theme** (`html[data-theme="light"]`):
```css
--bg: #c8d8f0;
--card: rgba(255,255,255,0.22);
--card-border: rgba(255,255,255,0.55);
--text: #0a1628;
--accent: #1248c8;
--danger: #c01414;
--success: #0a7a3e;
```

**Theme Toggle**: JavaScript adds/removes `data-theme="light"` on `<html>` element.

### Frosted-Glass Card Recipe

**MUST USE THIS for all cards, modals, page-header, navbar**:

```css
.card, .modal-card, .page-header, .navbar {
  background: var(--card);
  border: 1px solid var(--card-border);
  border-radius: var(--radius);  /* 22px */
  box-shadow: var(--shadow),
              inset 0 1px 0 rgba(255,255,255,0.55),  /* top edge highlight */
              inset 1px 0 0 rgba(255,255,255,0.25);  /* left edge highlight */
  backdrop-filter: blur(48px) saturate(180%) brightness(1.05);
  -webkit-backdrop-filter: blur(48px) saturate(180%) brightness(1.05);
}
```

**Critical**: The `inset` shadows simulate light catching the top-left edge (essential to glass effect).

### Component Reference

**Buttons**:
```css
.btn {
  /* Primary: Accent gradient, pill shape */
  background: linear-gradient(135deg, rgba(var(--accent-rgb), 0.95), rgba(112, 80, 255, 0.65));
  border-radius: 999px;
  padding: 10px 22px;
  font-weight: 700;
}

.btn-secondary {
  /* Ghost button */
  background: var(--surface-2);
  border: 1px solid var(--card-border);
}

.btn-danger {
  /* Destructive action */
  background: var(--danger);
}

.btn-small {
  padding: 7px 14px;
  font-size: 0.88rem;
}
```

**Form Fields**:
```html
<div class="field">
  <label for="inputId">Label</label>
  <input id="inputId" type="text" placeholder="Placeholder" />
</div>
```

**Inputs**:
```css
input, select, textarea {
  background: var(--input-bg);
  border: 1px solid var(--input-border);
  border-radius: 14px;
  padding: 10px 12px;
  color: var(--text);
}
```

**Select Dropdowns** (pill-shaped):
```html
<select class="navlink">
  <option value="">All</option>
  <option value="1">Option 1</option>
</select>
```

**Status Messages**:
```html
<div id="statusId" class="status" role="status" aria-live="polite"></div>

<!-- Via JavaScript: -->
setStatusById('statusId', 'Success message', 'success');
setStatusById('statusId', 'Error message', 'error');
```

**Modals** (MUST use this exact structure):
```html
<div id="modalId" class="modal" aria-hidden="true">
  <div class="modal-backdrop" data-close="1"></div>
  <div class="modal-card" role="dialog" aria-modal="true">
    <div class="modal-header">
      <h3>Modal Title</h3>
      <!-- For informational modals: -->
      <button class="btn btn-small btn-secondary" data-close="1">×</button>
    </div>
    <div class="modal-body">
      <!-- Content -->
    </div>
    <div class="modal-actions">
      <button class="btn btn-secondary" data-close="1">Cancel</button>
      <button class="btn" id="confirmBtn">Confirm</button>
    </div>
  </div>
</div>
```

**Toggle Switch** (glass-styled):
```html
<label class="toggle-switch">
  <input type="checkbox" id="toggleId" />
  <span class="toggle-slider"></span>
  <span class="toggle-label">Setting Name</span>
</label>
```

**Tables**:
```html
<div class="table-wrap">
  <table class="data-table">
    <thead>
      <tr>
        <th>Column 1</th>
        <th>Column 2</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td>Data 1</td>
        <td>Data 2</td>
      </tr>
    </tbody>
  </table>
</div>
```

### Animation & Motion

**Card Animation** (on page load):
```css
@keyframes cardFadeUp {
  from {
    opacity: 0;
    transform: translateY(20px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.card {
  animation: cardFadeUp 0.4s ease-out;
}

/* Stagger for multiple cards */
.card:nth-child(1) { animation-delay: 0.1s; }
.card:nth-child(2) { animation-delay: 0.2s; }
.card:nth-child(3) { animation-delay: 0.3s; }
```

**Respect reduced motion**:
```css
@media (prefers-reduced-motion: reduce) {
  * {
    animation-duration: 0.01ms !important;
    transition-duration: 0.01ms !important;
  }
}
```

---

## Code Standards

### PHP Standards

**1. File Header** (EVERY PHP file MUST start with):
```php
<?php

declare(strict_types=1);
```

**2. Page File Pattern**:
```php
<?php
declare(strict_types=1);
header('Content-Type: text/html; charset=utf-8');

require_once __DIR__ . '/php/db_connect.php';
require_once __DIR__ . '/php/_auth.php';
require_once __DIR__ . '/php/_navbar.php';

auth_require_page_access('page_name.php');

$pdo = get_pdo();

// ... fetch data for page ...

?><!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Page Title</title>
  <link rel="stylesheet" href="css/style.css?v=<?= time() ?>" />
</head>
<body>
  <?php render_portal_navbar('page_name.php'); ?>
  
  <main class="container container-top">
    <!-- Page content -->
  </main>
  
  <script src="js/core.js?v=<?= time() ?>"></script>
  <script src="js/navbar.js?v=<?= time() ?>"></script>
  <script src="js/page_name.js?v=<?= time() ?>"></script>
  <script>
    window.dmportal?.initNavbar?.({});
    window.dmportal?.initPageName?.();
  </script>
</body>
</html>
```

**3. API Endpoint Pattern**:
```php
<?php
declare(strict_types=1);
header('Content-Type: application/json');

require_once __DIR__ . '/db_connect.php';
require_once __DIR__ . '/_auth.php';

auth_require_login(true);  // JSON mode
// auth_require_roles(['admin', 'management'], true);

try {
    $pdo = get_pdo();
    
    // Input validation
    $param = trim((string)($_POST['param'] ?? ''));
    if ($param === '') {
        http_response_code(400);
        echo json_encode(['success' => false, 'error' => 'param is required.']);
        exit;
    }
    
    // Database operation (ALWAYS use prepared statements)
    $stmt = $pdo->prepare('SELECT * FROM table WHERE column = :param');
    $stmt->execute([':param' => $param]);
    $data = $stmt->fetchAll();
    
    // Success response
    echo json_encode(['success' => true, 'data' => $data]);
    
} catch (Throwable $e) {
    // Log error (for debugging)
    error_log('Error in endpoint: ' . $e->getMessage() . ' at ' . $e->getFile() . ':' . $e->getLine());
    
    // Generic error response (don't expose details to user)
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => 'Operation failed. Please try again.']);
}
```

**4. Helper Function Pattern**:
```php
<?php
declare(strict_types=1);

/**
 * Function description
 * 
 * @param PDO $pdo Database connection
 * @param int $id Record ID
 * @return array|null Record data or null
 */
function dmportal_helper_function(PDO $pdo, int $id): ?array
{
    $stmt = $pdo->prepare('SELECT * FROM table WHERE id = :id');
    $stmt->execute([':id' => $id]);
    $result = $stmt->fetch();
    return $result ?: null;
}
```

**5. PDO Prepared Statements** (MANDATORY):
```php
// ❌ NEVER:
$sql = "SELECT * FROM users WHERE id = {$_GET['id']}";
$sql = "SELECT * FROM users WHERE name = '" . $_POST['name'] . "'";

// ✅ ALWAYS:
$sql = 'SELECT * FROM users WHERE id = :id';
$stmt = $pdo->prepare($sql);
$stmt->execute([':id' => $id]);

// ✅ Multiple params:
$sql = 'SELECT * FROM students WHERE year_level = :year AND semester = :sem';
$stmt = $pdo->prepare($sql);
$stmt->execute([':year' => $yearLevel, ':sem' => $semester]);
```

**6. Error Handling**:
```php
try {
    // Database operations
} catch (PDOException $e) {
    // Handle specific DB errors
    if ((int)($e->errorInfo[1] ?? 0) === 1062) {
        // Duplicate entry
        bad_request('Record already exists.');
    }
    throw $e;  // Re-throw if not handled
} catch (Throwable $e) {
    // Log and return generic error
    error_log('Error: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => 'Operation failed.']);
}
```

---

### JavaScript Standards

**1. Module Pattern** (EVERY JS file MUST use):
```javascript
(function () {
  "use strict";
  
  function initPageName(options = {}) {
    // Get shared utilities
    const { fetchJson, escapeHtml, setStatusById, showError, showSuccess } = window.dmportal || {};
    
    // Page logic here
    async function loadData() {
      try {
        const payload = await fetchJson('php/get_data.php');
        if (!payload.success) throw new Error(payload.error || 'Failed to load');
        
        // Handle data...
        renderData(payload.data);
        
      } catch (err) {
        setStatusById('statusId', err.message || 'Failed to load data.', 'error');
        showError(err.message || 'Failed to load data.');
      }
    }
    
    function renderData(data) {
      const container = document.getElementById('containerId');
      if (!container) return;
      
      container.innerHTML = '';  // Clear first
      
      if (data.length === 0) {
        renderEmptyState(container, {
          icon: '📭',
          title: 'No data found',
          subtitle: 'Try adjusting your filters'
        });
        return;
      }
      
      data.forEach(item => {
        const div = document.createElement('div');
        div.className = 'item-card';
        div.textContent = escapeHtml(item.name);  // XSS-safe
        container.appendChild(div);
      });
    }
    
    // Initialize
    loadData();
  }
  
  // Register globally
  window.dmportal = window.dmportal || {};
  window.dmportal.initPageName = initPageName;
})();
```

**2. XSS Prevention** (MANDATORY):
```javascript
// ❌ NEVER:
element.innerHTML = userInput;
element.innerHTML = `<div>${userName}</div>`;

// ✅ ALWAYS use textContent or escapeHtml:
element.textContent = userInput;  // Safe for text
element.innerHTML = escapeHtml(userInput);  // Safe if HTML needed

// ✅ Building HTML safely:
const div = document.createElement('div');
div.className = 'class-name';
div.textContent = userInput;
container.appendChild(div);
```

**3. API Calls** (use fetchJson):
```javascript
// GET request
const data = await fetchJson('php/get_data.php?id=123');

// POST request
const fd = new FormData();
fd.append('name', name);
fd.append('email', email);

const result = await fetchJson('php/save_data.php', {
  method: 'POST',
  body: fd
});

if (!result.success) {
  throw new Error(result.error || 'Operation failed');
}
```

**4. Event Listeners**:
```javascript
// Form submit
form.addEventListener('submit', async (e) => {
  e.preventDefault();
  // Handle submit
});

// Button click
button.addEventListener('click', () => {
  // Handle click
});

// Delegated event (for dynamically added elements)
container.addEventListener('click', (e) => {
  const btn = e.target?.closest('button[data-action]');
  if (!btn) return;
  
  const action = btn.dataset.action;
  // Handle action
});
```

**5. Modal Management**:
```javascript
function openModal() {
  const modal = document.getElementById('modalId');
  modal.setAttribute('aria-hidden', 'false');
  modal.classList.add('open');
}

function closeModal() {
  const modal = document.getElementById('modalId');
  modal.setAttribute('aria-hidden', 'true');
  modal.classList.remove('open');
}

// Close handlers
modal.addEventListener('click', (e) => {
  if (e.target.dataset.close === '1') closeModal();
});

document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') closeModal();
});
```

---

### CSS Standards

**1. Use Variables (NEVER hardcode)**:
```css
/* ❌ NEVER: */
.card {
  background: rgba(255,255,255,0.08);
  border: 1px solid rgba(255,255,255,0.28);
  border-radius: 22px;
  color: #f5f8ff;
}

/* ✅ ALWAYS: */
.card {
  background: var(--card);
  border: 1px solid var(--card-border);
  border-radius: var(--radius);
  color: var(--text);
}
```

**2. Component Classes** (reuse existing):
```css
/* Prefer existing classes over custom: */
.btn, .btn-secondary, .btn-danger, .btn-small
.field, .field label, .field input
.card, .page-header
.status, .alert
.modal, .modal-card, .modal-header, .modal-body, .modal-actions
.navlink
.data-table, .table-wrap
```

**3. Custom Classes** (when needed):
```css
/* Specific component styling */
.component-name {
  /* Use semantic names */
  /* Avoid generic names like .item, .box, .container */
}

/* BEM naming for complex components */
.block__element--modifier {
  /* Example: .schedule-grid__cell--selected */
}
```

**4. Responsive Design**:
```css
/* Mobile-first approach */
.element {
  /* Base styles (mobile) */
}

@media (min-width: 768px) {
  .element {
    /* Tablet and up */
  }
}

@media (min-width: 1024px) {
  .element {
    /* Desktop */
  }
}
```

---

## API Conventions

### Response Format (STRICT)

**Success Response**:
```json
{
  "success": true,
  "data": {
    // ... actual data ...
  }
}
```

**Error Response**:
```json
{
  "success": false,
  "error": "User-friendly error message"
}
```

**HTTP Status Codes**:
- `200 OK` - Success
- `400 Bad Request` - Invalid input, validation failed
- `401 Unauthorized` - Not logged in
- `403 Forbidden` - Logged in but insufficient permissions
- `404 Not Found` - Resource doesn't exist
- `500 Internal Server Error` - Unexpected server error

### Request Methods

**GET** - Fetch data (no side effects)
```
php/get_students.php?year=1
php/get_courses.php?term_id=5
```

**POST** - Create, update, delete (state-changing operations)
```
php/add_student.php (POST with form data)
php/update_student.php (POST with form data)
php/delete_student.php (POST with student_id)
```

### Authentication in APIs

**All API endpoints MUST**:
```php
auth_require_login(true);  // JSON mode
```

**Role-restricted endpoints MUST ALSO**:
```php
auth_require_roles(['admin', 'management'], true);
```

### Input Validation Pattern

**Always validate before using**:
```php
// Required field
$name = trim((string)($_POST['name'] ?? ''));
if ($name === '') {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'name is required.']);
    exit;
}

// Email validation
$email = trim((string)($_POST['email'] ?? ''));
if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Invalid email format.']);
    exit;
}

// Integer validation
$id = isset($_POST['id']) && is_numeric($_POST['id']) ? (int)$_POST['id'] : 0;
if ($id <= 0) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Invalid ID.']);
    exit;
}

// Enum validation
$status = (string)($_POST['status'] ?? '');
$validStatuses = ['PRESENT', 'ABSENT', 'late'];
if (!in_array($status, $validStatuses, true)) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Invalid status.']);
    exit;
}
```

---

## Common Issues & Solutions

### Issue 1: Admin dropdown missing pages
**Symptoms**: assignments.php or architecture_map.php don't show in Admin dropdown

**Root Cause**: Pages not added to `admin_users.php` allowed pages checkboxes

**Solution**:
1. Open `admin_users.php`
2. Search for `<label class="chk"><input type="checkbox" name="allowed_pages[]"`
3. Add missing pages in BOTH:
   - Create user form (around line 100)
   - Edit user modal (around line 220)
4. Format:
```html
<label class="chk"><input type="checkbox" name="allowed_pages[]" value="assignments.php" /> Assignments</label>
<label class="chk"><input type="checkbox" name="allowed_pages[]" value="architecture_map.php" /> Architecture Map</label>
```
5. Existing users with custom `allowed_pages_json` need to be re-edited via UI

---

### Issue 2: "Column not found" SQL errors
**Symptoms**: `SQLSTATE[42S22]: Column not found: 1054 Unknown column 'year'`

**Root Cause**: Using wrong column name

**Common Mistakes**:
- Using `year` instead of `year_level`
- Using `allowed_pages` instead of `allowed_pages_json`
- Using `id` instead of `student_id` or `doctor_id`

**Solution**:
1. Check actual column names:
```sql
DESCRIBE students;
DESCRIBE courses;
DESCRIBE portal_users;
```
2. Update SQL queries to use correct columns
3. Check ALL occurrences (SELECT, WHERE, ORDER BY)

---

### Issue 3: Excel export fails
**Symptoms**: "Class 'XlsxWriter' not found" or file won't download

**Root Cause**: Using wrong class name or wrong API

**Solution**:
1. Copy from working export: `export_attendance_tracking.php`
2. Use correct class: `SimpleXlsxWriter` (not XlsxWriter)
3. Follow this pattern:
```php
require_once __DIR__ . '/_xlsx_writer.php';

$xlsx = new SimpleXlsxWriter();

$rows = [];
$rows[] = ['Column 1', 'Column 2'];  // Header
$rows[] = ['Data 1', 'Data 2'];      // Data row

$styleMap = [];
$styleMap[0] = [0 => 1, 1 => 1];  // Header style

$xlsx->addSheet('Sheet Name', $rows, [
    'styleMap' => $styleMap,
    'colWidths' => [0 => 30, 1 => 20],
]);

$xlsx->download('filename.xlsx');
exit;
```

---

### Issue 4: Students can't be added (year 2 or 3 fails)
**Symptoms**: "year_level must be 1-3" error even though year 2/3 selected

**Root Cause**: `normalize_year_level()` returns 0 before validation check

**Solution**:
1. Ensure validation happens AFTER normalize
2. Show actual received value in error:
```php
$yearLevel = (int)($_POST['year_level'] ?? 0);
$yearLevel = normalize_year_level($yearLevel);

if ($yearLevel <= 0) {
    bad_request('year_level must be 1, 2, or 3. Received: ' . ($_POST['year_level'] ?? 'none'));
}
```

---

### Issue 5: Teachers can't take attendance (time window)
**Symptoms**: "Attendance window has closed" even though it's during lecture

**Root Causes**:
1. Server timezone not set to Cairo
2. Week start_date incorrect
3. Time window enforcement enabled

**Solutions**:
1. Check PHP timezone:
```php
date_default_timezone_set('Africa/Cairo');
```

2. Verify week start_date is correct Monday date

3. Disable timeout enforcement (temporary):
   - Admin Panel → System Settings
   - Toggle "Attendance Timeout Enforcement" to OFF
   - Or SQL: `UPDATE system_settings SET setting_value = '1' WHERE setting_key = 'attendance_timeout_disabled'`

---

### Issue 6: Dropdown styling broken/ugly
**Symptoms**: Dropdown options have no styling or wrong styling

**Root Cause**: Missing select option CSS or overridden

**Solution**:
Options styling is in `css/style.css` around line 1022:
```css
select option {
  background: var(--dropdown-bg);
  color: var(--text);
  padding: 12px 14px;
  border-radius: 8px;
  /* ... more styles ... */
}
```

If broken, copy from another working project file or restore from backup.

---

### Issue 7: Files won't upload (assignments/lectures)
**Symptoms**: Upload fails silently or returns error

**Root Causes**:
1. File size exceeds PHP limit
2. Directory permissions incorrect
3. Invalid file type

**Solutions**:
1. Check PHP settings (`php.ini`):
```ini
upload_max_filesize = 50M
post_max_size = 50M
```

2. Check directory exists and writable:
```powershell
New-Item -Path "C:\xampp\htdocs\assignments\" -ItemType Directory -Force
New-Item -Path "C:\xampp\htdocs\lectures\" -ItemType Directory -Force
```

3. Validate file types in PHP:
```php
$allowedTypes = ['application/pdf', 'application/vnd.ms-powerpoint', 
                 'application/vnd.openxmlformats-officedocument.presentationml.presentation'];
if (!in_array($_FILES['file']['type'], $allowedTypes)) {
    die(json_encode(['success' => false, 'error' => 'Invalid file type. Only PDF and PPTX allowed.']));
}
```

---

## Testing & Deployment

### Pre-Deployment Testing Checklist

**Before copying ANY file to htdocs:**

✅ **1. PHP Syntax Check**
```powershell
php -l "path\to\file.php"
```

✅ **2. Browser Console Check**
- Open page in browser
- F12 → Console tab
- Fix any JavaScript errors (red messages)

✅ **3. Network Tab Check**
- F12 → Network tab
- Perform actions (load data, submit form)
- Check for failed requests (red status codes)
- Verify API responses are valid JSON

✅ **4. Functional Testing**
Test each user interaction:
- [ ] Page loads without errors
- [ ] Filters work (dropdowns update data)
- [ ] Forms submit successfully
- [ ] Modals open/close correctly
- [ ] Data displays correctly
- [ ] Error messages show appropriately

✅ **5. Mobile Responsive Check**
- F12 → Toggle device toolbar (Ctrl+Shift+M)
- Test on:
  - [ ] Mobile (375px width)
  - [ ] Tablet (768px width)
  - [ ] Desktop (1920px width)

✅ **6. Role-Based Testing**
Test page as different roles:
- [ ] Admin (full access)
- [ ] Management (most access)
- [ ] Teacher (limited to own courses)
- [ ] Student (read-only)

✅ **7. Database Integrity Check**
After mutations (add/update/delete):
```sql
-- Verify data is correct
SELECT * FROM table WHERE id = X;

-- Check relationships intact
SELECT * FROM related_table WHERE foreign_key = X;
```

---

### Deployment Process

**Step 1: Copy Files**
```powershell
# Single file
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\file.php" "C:\xampp\htdocs\file.php" -Force

# Multiple files
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\js\*" "C:\xampp\htdocs\js\" -Force
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\php\*" "C:\xampp\htdocs\php\" -Force
```

**Step 2: Clear Browser Cache**
```
Hard refresh: Ctrl+Shift+R
Or: Clear browser cache completely
```

**Step 3: Test Live**
- Navigate to `http://localhost/`
- Test changed functionality
- Check Apache error log: `C:\xampp\apache\logs\error.log`

**Step 4: Monitor for Issues**
- Watch error log for PHP errors
- Check browser console for JS errors
- Test all affected pages

---

### Rollback Procedure

**If deployment breaks something:**

**1. Immediate Rollback**
```powershell
# Restore from backup (if you made one)
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\backup\file.php" "C:\xampp\htdocs\file.php" -Force

# Or restore from Git
git checkout HEAD -- file.php
Copy-Item "file.php" "C:\xampp\htdocs\file.php" -Force
```

**2. Database Rollback** (if database changed)
```sql
-- Restore from backup SQL file
-- In phpMyAdmin: Import → choose backup file
```

**3. Clear Cache Again**
```
Ctrl+Shift+R in browser
```

---

### Backup Procedures

**Before Major Changes:**

**1. Backup Database**
```
phpMyAdmin → Export → Custom → Format: SQL → Go
Save as: digital_marketing_portal_backup_YYYYMMDD_HHMMSS.sql
```

**2. Backup Files**
```powershell
# Copy entire htdocs
Copy-Item -Path "C:\xampp\htdocs\" -Destination "C:\backups\htdocs_backup_$(Get-Date -Format 'yyyyMMdd_HHmmss')\" -Recurse
```

**3. Git Commit** (recommended)
```powershell
cd "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\"
git add .
git commit -m "Backup before [feature name]"
```

---

## File Structure

```
C:\xampp\htdocs\  (LIVE SERVER)
│
├── index.php                    - Admin/management dashboard
├── login.php                    - Login page
├── dashboard.php                - Redirect handler
│
├── admin_users.php              - User account management
├── admin_students.php           - Student management + Excel export
├── admin_doctors.php            - Doctor management
├── admin_courses.php            - Course management
├── admin_panel.php              - Admin control panel (DB, settings)
├── architecture_map.php         - File/dependency visualization
│
├── schedule_builder.php         - Weekly schedule editor
├── attendance.php               - Mark student attendance
├── evaluation.php               - Grade config + entry
├── evaluation_reports.php       - Grade reports
├── lectures.php                 - Upload/download materials
├── assignments.php              - Assignment CRUD + submissions
├── doctor.php                   - Teacher schedule view
├── students.php                 - Student schedule view
├── student_dashboard.php        - Student metrics dashboard
├── availability.php             - Doctor unavailability management
├── profile.php                  - User profile edit
│
├── hours_report.php             - Reports hub
├── hours_report_detail.php      - Detailed hours breakdown
├── attendance_report.php        - Attendance tracking reports
│
├── css/
│   ├── style.css                - Main stylesheet (glassmorphism)
│   ├── mobile-optimizations.css - Mobile responsive rules
│   ├── admin_users.css          - Page-specific styles
│   ├── assignments.css
│   ├── availability.css
│   └── lectures.css
│
├── js/
│   ├── core.js                  - Shared utilities (fetchJson, escapeHtml, etc.)
│   ├── navbar.js                - Navbar logic (dropdowns, theme toggle)
│   ├── admin_students.js        - Student management page logic
│   ├── admin_users.js           - User management page logic
│   ├── assignments.js           - Assignments page logic
│   ├── attendance.js            - Attendance page logic
│   ├── evaluation.js            - Evaluation page logic
│   ├── lectures.js              - Lectures page logic
│   ├── schedule_builder.js      - Schedule builder page logic
│   ├── admin_professor_tracking.js - Professor attendance tracking
│   └── [page].js                - One JS file per page (IIFE pattern)
│
├── php/
│   ├── db_connect.php           - Database connection (get_pdo())
│   ├── _auth.php                - Auth functions
│   ├── _navbar.php              - Navbar renderer
│   ├── _term_helpers.php        - Term/semester functions
│   ├── _slot_time_helpers.php   - Lecture time window calculations
│   ├── _attendance_session_helpers.php - Attendance session management
│   ├── _attendance_schema_helpers.php - Attendance table creation
│   ├── _course_hours_helpers.php - Hours calculation
│   ├── _evaluation_schema_helpers.php - Evaluation table management
│   ├── _system_settings_helpers.php - System settings functions
│   ├── _students_schema_helpers.php - Student normalization functions
│   ├── _xlsx_writer.php         - SimpleXlsxWriter class
│   │
│   ├── get_students.php         - Fetch students list
│   ├── get_courses.php          - Fetch courses list
│   ├── get_doctors.php          - Fetch doctors list
│   ├── get_assignments.php      - Fetch assignments
│   ├── get_schedule.php         - Fetch weekly schedule
│   ├── get_*.php                - GET API endpoints (fetch data)
│   │
│   ├── add_student.php          - Create student
│   ├── update_student.php       - Update student
│   ├── delete_student.php       - Delete student
│   ├── save_*.php, create_*.php, update_*.php, delete_*.php - POST API endpoints
│   │
│   ├── export_students_excel.php - Student list Excel export
│   ├── export_attendance_tracking.php - Attendance report Excel
│   ├── export_professor_tracking.php - Professor attendance Excel
│   ├── export_teacher_schedules_excel.php - Teacher schedules Excel
│   └── export_*.php             - Excel/PDF export endpoints
│
├── images/
│   └── professors/
│       ├── Default.jpg          - Fallback professor image
│       ├── doctor_name.jpg      - Professor profile images
│       └── *.jpg, *.png         - Various formats supported
│
├── lectures/                    - Uploaded lecture files
│   └── {CourseName}/
│       └── filename.pdf
│
├── assignments/                 - Assignment files
│   └── {assignment_id}/
│       ├── teacher_file.pdf     - Teacher-uploaded files
│       └── submissions/
│           └── {student_id}/
│               └── student_file.pdf - Student submissions
│
├── .env                         - Configuration (DB credentials, keys)
├── .htaccess                    - Apache config (if needed)
│
├── project.md                   - This file (project context)
├── DATABASE_SCHEMA.md           - Complete database schema
└── *.md                         - Other documentation files
```

---

## Helper Functions Quick Reference

### `php/_auth.php`
```php
auth_require_login(bool $json = false): void
auth_require_roles(array $roles, bool $json = false): void
auth_require_page_access(string $page): void
auth_current_user(): ?array
auth_can_access_page(string $page): bool
auth_allowed_pages_for_user(array $user): ?array
auth_render_nav_link(string $href, string $label, string $activePage): void
```

### `php/_students_schema_helpers.php`
```php
normalize_program(string $p): string  // Returns 'Digital Marketing' or 'Other'
normalize_year_level(int $y): int     // Returns 1-3, or 0 if invalid
```

### `php/_term_helpers.php`
```php
dmportal_get_active_term(PDO $pdo): ?array
dmportal_get_term_by_id(PDO $pdo, int $termId): ?array
dmportal_close_all_terms(PDO $pdo): void
dmportal_activate_term(PDO $pdo, int $termId): void
dmportal_get_all_terms(PDO $pdo): array
```

### `php/_slot_time_helpers.php`
```php
dmportal_slot_times(bool $isRamadan): array
dmportal_schedule_lecture_range(string $weekStart, bool $isRamadan, string $day, int $slot, int $extraMin = 0): ?array
dmportal_can_take_attendance_now(PDO $pdo, string $weekStart, bool $isRamadan, string $day, int $slot, int $extra = 0): bool
```

### `php/_system_settings_helpers.php`
```php
dmportal_get_system_setting(PDO $pdo, string $key, string $default = ''): string
dmportal_set_system_setting(PDO $pdo, string $key, string $value): void
dmportal_is_page_disabled(PDO $pdo, string $page, string $role): bool
```

### `php/_xlsx_writer.php`
```php
class SimpleXlsxWriter {
    public function addSheet(string $name, array $rows, array $options = []): int
    public function download(string $filename): void
    public function styleFill(string $hexColor): int
    public function styleHeader(): int
    public function styleCell(): int
    public function styleCellSmall(): int
}
```

### `php/_activity_log_helpers.php`
```php
dmportal_ensure_activity_logs_table(PDO $pdo): void
dmportal_get_client_ip(): string
dmportal_log_activity(PDO $pdo, string $actionType, string $actionCategory, array $options = []): void
dmportal_get_activity_logs(PDO $pdo, array $filters = []): array
dmportal_get_activity_logs_count(PDO $pdo, array $filters = []): int
dmportal_delete_old_activity_logs(PDO $pdo, int $days = 3): int
dmportal_get_activity_action_types(PDO $pdo): array
dmportal_get_activity_action_categories(PDO $pdo): array
```

### `js/core.js` (`window.dmportal.*`)
```javascript
fetchJson(url, options = {})                    // Fetch + parse JSON, throw on error
setStatusById(id, msg, type = '')              // Update .status element
escapeHtml(str)                                // XSS-safe HTML escaping
showError(msg, duration = 5000)                // Toast notification (red)
showSuccess(msg, duration = 3500)              // Toast notification (green)
showInfo(msg, duration = 3500)                 // Toast notification (blue)
renderEmptyState(container, {icon, title, subtitle})
formatHours(hours)                             // Format to 2 decimals
createProfessorImage(name, filename, className) // <img> with Default.jpg fallback
getPageFilters()                               // Get localStorage filters
setPageFilters(filters)                        // Save filters + broadcast
```

---

## Recent Updates (December 2026)

### Latest Changes
- **Activity Monitoring System**: Complete activity logging with auto-archive/cleanup (runs every 3 days at 10 PM)
  - Logs: logins, logouts, page views, CRUD operations, file operations, settings changes
  - Admin panel tab with filters, search, pagination, Excel export
  - Automated archiving before deletion (C:\activity_logs_archive\)
  - Setup via `setup_activity_logs_schedule.bat` (run as admin)
- **Student Export Excel**: Added email column, fixed SQL column names (`year_level`)
- **Student Management CSS**: Fixed filter layout, improved alignment
- **Dropdown Styling**: Enhanced glassmorphism with rounded corners and gradient hover states
- **Admin Users Page**: Added `assignments.php` and `architecture_map.php` to allowed pages checkboxes
- **Professor Attendance Tracking**: Added Year column and Year filter (client-side + server-side)
- **Database Documentation**: Created comprehensive `DATABASE_SCHEMA.md` with ERD specifications
- **Project Documentation**: Complete rewrite of `project.md` with mandatory orders, standards, and procedures

### Previous Updates (2026)
- Multi-teacher course support with split hours allocation
- Attendance grace period extended to 30 minutes
- Admin toggle for attendance timeout enforcement
- Mobile UI optimizations (sticky headers, hidden columns)
- Professor image fallback system
- Enhanced Excel export infrastructure (`SimpleXlsxWriter`)
- Teacher schedule export (multi-sheet, nationality filter)

---

## Troubleshooting Resources

**Error Logs**:
- Apache: `C:\xampp\apache\logs\error.log`
- PHP errors logged via `error_log()` appear in Apache log

**Browser DevTools**:
- Console (F12): JavaScript errors
- Network (F12): Failed API calls, response inspection
- Elements (F12): Inspect HTML/CSS

**Database**:
- phpMyAdmin: `http://localhost/phpmyadmin`
- MySQL CLI: `C:\xampp\mysql\bin\mysql.exe -u root`

**Quick Diagnostics**:
```php
// Add to top of problem page (temporary):
ini_set('display_errors', '1');
error_reporting(E_ALL);

// Debug session:
print_r($_SESSION);

// Debug POST data:
print_r($_POST);

// Debug database query:
print_r($stmt->fetchAll());
```

**Common Commands**:
```powershell
# Check PHP syntax
php -l file.php

# View last 50 lines of error log
Get-Content C:\xampp\apache\logs\error.log -Tail 50

# Restart Apache
# XAMPP Control Panel → Apache → Stop → Start
```

---

## Summary: What You MUST Do

### Every Time You Code:

1. ✅ **Copy First** - Search for similar code, copy working patterns
2. ✅ **Verify Columns** - Check database column names before SQL
3. ✅ **Follow Standards** - PHP: `declare(strict_types=1)`, prepared statements. JS: IIFE, escapeHtml. CSS: variables
4. ✅ **Test Locally** - Load page, check console, test interactions
5. ✅ **Copy to htdocs** - Deploy to `C:\xampp\htdocs\`
6. ✅ **Update Docs** - Add to project.md recent updates

### Never Do:

- ❌ Write new code without searching for similar patterns first
- ❌ Concatenate SQL queries (SQL injection risk)
- ❌ Use `innerHTML` without escapeHtml (XSS risk)
- ❌ Hardcode colors/sizes in CSS (breaks theming)
- ❌ Skip copying files to htdocs (changes won't be live)
- ❌ Forget to update project.md after changes

---

**This document is the law for this project. Follow it strictly.**

*Last Updated: December 2026*
*Next Review: After major feature additions*


---

## Recent Features Added

### Student Attendance Tracking (Nov 5, 2026)

**Location**: Admin Panel → Reports & Tracking tab → Student Attendance Tracking section

**Files Created**:
- `js/admin_student_tracking.js` - Frontend UI logic
- `php/export_student_tracking.php` - Excel export backend
- `php/get_students_by_year.php` - API to fetch students by year level
- Modified `php/get_courses.php` - Added year_level filter support

**Purpose**: Export individual student attendance records organized by subject and week in Excel format.

**Features**:
- Select year level (required)
- Filter by individual student or all students in year
- Filter by specific subject or all subjects
- Filter by term/semester
- Filter by week range (from/to)
- Generates one Excel sheet per student
- Layout: Subjects as columns, Weeks/Days as rows
- Color-coded cells: P (Present/Green), A (Absent/Red), E (Excused/Blue), L (Late/Yellow)

**Export Structure**:
- One sheet per student (sheet name = student name, max 31 chars)
- Week headers group days
- Only shows days where attendance was actually taken
- Uses same week system as Professor Attendance Tracking

**Usage Flow**:
1. Select year level (dropdown populates students and courses)
2. Optionally filter by student, subject, term, weeks
3. Click "📥 Export Excel"
4. Downloads: `student_attendance_year_X_YYYY-MM-DD_HHMMSS.xlsx`

**Copy to Production**:
```powershell
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\js\admin_student_tracking.js" "C:\xampp\htdocs\js\" -Force
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\php\export_student_tracking.php" "C:\xampp\htdocs\php\" -Force
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\php\get_students_by_year.php" "C:\xampp\htdocs\php\" -Force
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\admin_panel.php" "C:\xampp\htdocs\" -Force
Copy-Item "c:\Users\Ablaven\Desktop\WebSties\DM_Portal\php\get_courses.php" "C:\xampp\htdocs\php\" -Force
```


---

## 🚨 Common Mistakes & Fixes (CRITICAL REFERENCE)

**Purpose**: This section documents recurring mistakes that have caused bugs, wasted time, and required repeated fixes. **READ THIS BEFORE CODING**.

---

### 1. Database Connection Mistakes

| ❌ WRONG | ✅ CORRECT | Why |
|----------|------------|-----|
| `require_once '_db.php';` | `require_once 'php/db_connect.php';` | Old file was renamed, `_db.php` doesn't exist |
| `require_once 'db_connect.php';` | `require_once __DIR__ . '/php/db_connect.php';` | Use `__DIR__` for correct relative paths |
| `$db = new PDO(...)` | `$pdo = get_pdo();` | Use helper function, handles errors + config |
| `getPdo()` or `get_PDO()` | `get_pdo()` | Function name is lowercase with underscore |

**Pattern to Always Use**:
```php
<?php
declare(strict_types=1);
require_once __DIR__ . '/php/db_connect.php';
$pdo = get_pdo();
```

---

### 2. Column Name Mistakes

| Table | ❌ WRONG | ✅ CORRECT | How to Verify |
|-------|----------|------------|---------------|
| `students` | `year` | `year_level` | `DESCRIBE students;` |
| `courses` | `year` | `year_level` | `DESCRIBE courses;` |
| `portal_users` | `allowed_pages` | `allowed_pages_json` | `DESCRIBE portal_users;` |
| `students` | `semester_num` | `semester` | `DESCRIBE students;` |
| `courses` | `semester_num` | `semester` | `DESCRIBE courses;` |
| `students` | `id` | `student_id` | Primary key varies by table |
| `doctors` | `id` | `doctor_id` | Primary key varies by table |
| `courses` | `id` | `course_id` | Primary key varies by table |
| `portal_users` | `id` | `user_id` | Primary key varies by table |

**Before Writing ANY SQL Query**:
```sql
-- In phpMyAdmin or MySQL CLI:
DESCRIBE table_name;

-- Example output shows ACTUAL column names:
-- Field          | Type         | Null | Key
-- year_level     | int          | NO   |
-- semester       | int          | NO   |
-- allowed_pages_json | text     | YES  |
```

**Code Example (WRONG vs CORRECT)**:
```php
// ❌ WRONG:
$sql = 'SELECT * FROM students WHERE year = :year';

// ✅ CORRECT:
$sql = 'SELECT * FROM students WHERE year_level = :year';
```

---

### 3. Table Name Mistakes

| ❌ WRONG | ✅ CORRECT | Context |
|----------|------------|---------|
| `doctor_unavailability` | `unavailability` | Unavailability tracking table |
| `portal_user` | `portal_users` | User accounts (plural) |
| `student` | `students` | Student records (plural) |
| `doctor` | `doctors` | Teacher records (plural) |
| `course` | `courses` | Course definitions (plural) |

**Pattern**: Most tables are plural. Check `DATABASE_SCHEMA.md` or run:
```sql
SHOW TABLES;
```

---

### 4. Function Name & Scope Mistakes

| ❌ WRONG | ✅ CORRECT | Context |
|----------|------------|---------|
| `escapeHtml(text)` | `window.dmportal.escapeHtml(text)` | Must use full namespace in JS |
| `get_PDO()` | `get_pdo()` | Lowercase with underscore |
| `auth_require_role()` | `auth_require_roles()` | Plural, takes array |
| `dmportal_slot_time()` | `dmportal_slot_times()` | Plural, returns array |

**JavaScript Scope Issue**:
```javascript
// ❌ WRONG (escapeHtml not in scope):
function showConfirm(message) {
    const html = `<div>${escapeHtml(message)}</div>`;
}

// ✅ CORRECT (use full namespace):
function showConfirm(message) {
    const html = `<div>${window.dmportal.escapeHtml(message)}</div>`;
}

// ✅ ALSO CORRECT (destructure at top):
const { escapeHtml } = window.dmportal;
function showConfirm(message) {
    const html = `<div>${escapeHtml(message)}</div>`;
}
```

---

### 5. Class Name Mistakes (Excel Export)

| ❌ WRONG | ✅ CORRECT | Why |
|----------|------------|-----|
| `XlsxWriter` | `SimpleXlsxWriter` | Library class is named `SimpleXlsxWriter` |
| `new XlsxWriter()` | `SimpleXlsxWriter::create($filename)` | Use static factory method |
| `$xlsx->addSheet($rows)` | `$xlsx->addSheet($rows, $options)` | Second param for styles/config |

**Pattern to Always Use**:
```php
require_once __DIR__ . '/php/SimpleXlsxWriter.php';

$xlsx = SimpleXlsxWriter::create('export.xlsx');
$xlsx->addSheet($rows, [
    'headers' => $headers,
    'widths' => [20, 30, 15],
]);
$xlsx->close();
```

---

### 6. Modal Structure Mistakes

**Problem**: Codebase has TWO different modal HTML structures.

**Structure A** (schedule_builder.php, assignments.php):
```html
<div class="modal" aria-hidden="true">
  <div class="modal-backdrop"></div>
  <div class="modal-card" role="dialog">
    <div class="modal-header">...</div>
    <div class="modal-body">...</div>
    <div class="modal-actions">...</div>
  </div>
</div>
```

**Structure B** (older pages):
```html
<div class="modal-overlay">
  <div class="modal-box">
    <div class="modal-header">...</div>
    <div class="modal-content">...</div>
    <div class="modal-footer">...</div>
  </div>
</div>
```

**✅ ALWAYS USE Structure A** (modern standard):
- `.modal` = outer container
- `.modal-backdrop` = dark overlay
- `.modal-card` = white content box
- `.modal-header`, `.modal-body`, `.modal-actions` = sections

**Opening/Closing Pattern**:
```javascript
// Open:
modal.style.display = 'flex';
modal.setAttribute('aria-hidden', 'false');

// Close:
modal.setAttribute('aria-hidden', 'true');
modal.style.display = 'none';
```

---

### 7. CSS Sticky Positioning Issues

**Problem**: Sticky positioning breaks when parent has `transform`, `will-change`, or custom scroll handling.

| ❌ BREAKS STICKY | ✅ FIXES STICKY |
|------------------|-----------------|
| `.parent { transform: translateZ(0); }` | Remove transform from parent |
| `.parent { will-change: transform; }` | Remove will-change from parent |
| Custom `scrollLeft` manipulation | Use native CSS `overflow-x: scroll` |
| Touch event handlers modifying scroll | Let browser handle scroll natively |

**Example Fix**:
```css
/* ❌ WRONG (sticky won't work): */
.schedule-grid {
    will-change: transform;
}
.schedule-grid th {
    position: sticky;
    left: 0;
}

/* ✅ CORRECT: */
.schedule-grid {
    /* Remove will-change */
}
.schedule-grid th {
    position: sticky;
    left: 0;
}
```

**Testing Sticky**:
```javascript
// Check if sticky is working:
getComputedStyle(element).position === 'sticky'  // Should be true

// Check parent doesn't break it:
getComputedStyle(parent).transform === 'none'  // Should be 'none'
```

---

### 8. Foreign Key Constraint Mistakes

**Problem**: Auto-creating tables with foreign keys fails if referenced table doesn't exist yet.

**❌ WRONG** (fails if `doctors` table doesn't exist):
```sql
CREATE TABLE IF NOT EXISTS unavailability (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    reason VARCHAR(255),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);
```

**✅ CORRECT** (create without constraints when auto-creating):
```sql
CREATE TABLE IF NOT EXISTS unavailability (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    reason VARCHAR(255)
    -- No foreign key constraint
);
```

**When to Use Foreign Keys**:
- ✅ In manual schema files (e.g., `database_schema.sql`)
- ✅ In migration scripts (when you control execution order)
- ❌ In `db_connect.php` auto-table creation
- ❌ In `php/` endpoints that create tables

---

### 9. JavaScript Module Pattern Mistakes

**Problem**: Variables/functions not accessible between modules or globally.

**❌ WRONG** (function not accessible):
```javascript
(function() {
    'use strict';
    
    function showConfirm(message) {
        // ...
    }
    
    // showConfirm is NOT accessible outside this IIFE
})();
```

**✅ CORRECT** (expose to namespace):
```javascript
(function() {
    'use strict';
    
    function showConfirm(message) {
        // ...
    }
    
    // Expose to global namespace:
    window.dmportal = window.dmportal || {};
    window.dmportal.showConfirm = showConfirm;
})();

// Now accessible as:
window.dmportal.showConfirm('Are you sure?');
```

---

### 10. JSON Response Mistakes

**Problem**: Forgetting `Content-Type: application/json` or returning non-JSON.

**❌ WRONG**:
```php
<?php
require_once 'php/db_connect.php';
$pdo = get_pdo();

echo json_encode(['success' => true]);  // Missing header!
```

**✅ CORRECT**:
```php
<?php
declare(strict_types=1);
header('Content-Type: application/json');  // FIRST LINE after <?php

require_once __DIR__ . '/db_connect.php';
$pdo = get_pdo();

echo json_encode(['success' => true]);
```

**API Endpoint Template**:
```php
<?php
declare(strict_types=1);
header('Content-Type: application/json');

require_once __DIR__ . '/_auth.php';
require_once __DIR__ . '/db_connect.php';

auth_require_login(true);  // true = JSON error response

try {
    $pdo = get_pdo();
    
    // ... logic ...
    
    echo json_encode([
        'success' => true,
        'data' => $result
    ]);
    
} catch (Throwable $e) {
    error_log('Error in endpoint: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Operation failed'
    ]);
}
```

---

### 11. File Path Mistakes

**Problem**: Wrong relative paths break includes.

| ❌ WRONG | ✅ CORRECT | Context |
|----------|------------|---------|
| `require_once 'php/_auth.php';` | `require_once __DIR__ . '/php/_auth.php';` | From root file |
| `require_once '../php/_auth.php';` | `require_once __DIR__ . '/_auth.php';` | From `php/` file |
| `require_once '_auth.php';` | `require_once __DIR__ . '/_auth.php';` | From `php/` file |

**Pattern by Location**:

**From root (e.g., `admin_students.php`)**:
```php
require_once __DIR__ . '/php/db_connect.php';
require_once __DIR__ . '/php/_auth.php';
```

**From `php/` folder (e.g., `php/get_students.php`)**:
```php
require_once __DIR__ . '/db_connect.php';
require_once __DIR__ . '/_auth.php';
```

---

### 12. Date/Time Mistakes

**Problem**: Timezone not set, causing incorrect time calculations.

**❌ WRONG** (uses server default timezone):
```php
$now = new DateTime();
$slotStart = new DateTime('08:30');
```

**✅ CORRECT** (explicit timezone):
```php
$tz = new DateTimeZone('Africa/Cairo');
$now = new DateTime('now', $tz);
$slotStart = new DateTime('08:30', $tz);
```

**Slot Time Helpers** (use these instead):
```php
require_once __DIR__ . '/php/_slot_time_helpers.php';

$slotTimes = dmportal_slot_times($isRamadan);  // Returns array of times
$range = dmportal_schedule_lecture_range($scheduleId);  // Returns start/end/status
$canTake = dmportal_can_take_attendance_now($pdo, $scheduleId);  // Boolean
```

---

### 13. Authentication Mistakes

**Problem**: Wrong function or missing role check.

| ❌ WRONG | ✅ CORRECT | Why |
|----------|------------|-----|
| `auth_require_login();` | `auth_require_login(true);` | In API endpoints, use JSON mode |
| `auth_require_role('admin');` | `auth_require_roles(['admin'], true);` | Function is plural, takes array |
| No auth check | `auth_require_login(true);` | ALL API endpoints need auth |

**Pattern for API Endpoints**:
```php
<?php
declare(strict_types=1);
header('Content-Type: application/json');

require_once __DIR__ . '/_auth.php';
auth_require_login(true);  // Returns 401 JSON if not logged in
auth_require_roles(['admin', 'management'], true);  // Returns 403 JSON if wrong role

// ... rest of endpoint ...
```

---

### 14. Cache Busting Mistakes

**Problem**: Browser caches old JS/CSS files after changes.

**❌ WRONG** (no version):
```html
<script src="js/availability.js"></script>
<link rel="stylesheet" href="css/style.css">
```

**✅ CORRECT** (version string):
```html
<script src="js/availability.js?v=20261110a"></script>
<link rel="stylesheet" href="css/style.css?v=20261110">
```

**Version Format**: `YYYYMMDD` + optional letter (`a`, `b`, `c`) for multiple updates same day.

**When to Update**:
- ✅ Every time you modify a JS or CSS file
- ✅ Increment letter if multiple changes same day
- ❌ Don't update if file unchanged

---

### 15. SQL Query Mistakes

**❌ WRONG** (SQL injection, wrong escaping):
```php
$sql = "SELECT * FROM students WHERE year_level = " . $_GET['year'];
$sql = "SELECT * FROM students WHERE name LIKE '%" . $_GET['name'] . "%'";
```

**✅ CORRECT** (prepared statements):
```php
$sql = 'SELECT * FROM students WHERE year_level = :year';
$stmt = $pdo->prepare($sql);
$stmt->execute([':year' => $year]);

$sql = 'SELECT * FROM students WHERE name LIKE :name';
$stmt = $pdo->prepare($sql);
$stmt->execute([':name' => '%' . $searchTerm . '%']);
```

**Pattern**: ALWAYS use prepared statements with named parameters (`:paramName`).

---

### 16. Empty State Handling Mistakes

**Problem**: Not handling empty results gracefully.

**❌ WRONG**:
```javascript
fetch('php/get_students.php')
    .then(r => r.json())
    .then(data => {
        // Assumes data.students always exists
        data.students.forEach(student => { /* ... */ });
    });
```

**✅ CORRECT**:
```javascript
fetch('php/get_students.php')
    .then(r => r.json())
    .then(data => {
        if (!data.success) {
            showError(data.error || 'Failed to load students');
            return;
        }
        
        if (!data.students || data.students.length === 0) {
            container.innerHTML = '<p class="empty-state">No students found.</p>';
            return;
        }
        
        data.students.forEach(student => { /* ... */ });
    });
```

---

### 17. Copy-Paste Mistakes

**Problem**: Copying code but forgetting to rename variables/IDs.

**Common Issues**:
- ✅ Copied SQL but forgot to change table name
- ✅ Copied HTML but forgot to change IDs (causes duplicate IDs)
- ✅ Copied function but forgot to rename it (overwrites original)
- ✅ Copied API endpoint but forgot to change column names

**Checklist After Copy-Paste**:
1. [ ] Rename all table names
2. [ ] Rename all column names (check with `DESCRIBE`)
3. [ ] Rename all function names
4. [ ] Rename all HTML IDs
5. [ ] Rename all CSS classes (if needed)
6. [ ] Update comments to reflect new purpose
7. [ ] Test immediately

---

### 18. Forgetting to Update Permissions & Architecture Map ⚠️ CRITICAL

**Problem**: Creating new pages/features but forgetting to update role permissions and architecture documentation.

**Symptoms**:
- ❌ "I can't see the new page!" (only admin can access)
- ❌ Architecture map outdated (hasn't been updated in a long time)
- ❌ Users with `allowed_pages_json = NULL` can't access new features
- ❌ New endpoints/pages not documented

**✅ MANDATORY When Creating New Page/Feature**:

**1. Update `php/_auth.php` → `getDefaultAllowedPages()` function**
```php
case 'management':
    return [
        'dashboard.php',
        'doctor.php',
        'your_new_page.php',  // ← ADD YOUR PAGE HERE
    ];
```

**2. Update `architecture_map.php`**
```php
[
    'name' => 'Your New Page',
    'file' => 'your_new_page.php',
    'category' => 'reports',
    'roles' => ['admin', 'management'],
    'description' => 'What this page does',
    'status' => 'active',
    'dependencies' => ['php/db_connect.php'],
    'apis' => ['php/get_data.php'],
],
```

**3. Test with Multiple Roles**
- Login as each role that should have access
- Verify they can see and use the page
- Verify other roles are blocked (403/redirect)

**Why This Is Critical**:
- Most users have `allowed_pages_json = NULL` (rely on defaults)
- Architecture map is system documentation (outdated = confusion)
- Skipping this = only admins can use new features
- Hard to debug permission issues later

**Where to Add**:
| Role | Add Where | Example |
|------|-----------|---------|
| Management | `case 'management'` in `_auth.php` | Reports, analytics |
| Teacher | `case 'teacher'` in `_auth.php` | Course tools, grading |
| Student | `case 'student'` in `_auth.php` | Student-facing features |
| All Roles | All cases | Profile, dashboard |



## Quick Reference Cheat Sheet

**Before ANY Code Change**:
```
1. Read relevant section of project.md
2. Run DESCRIBE table_name; for ANY SQL
3. Check existing similar code (search first!)
4. Copy working pattern, adapt carefully
5. Test locally
6. Copy to C:\xampp\htdocs\
7. Update version numbers (?v=YYYYMMDD)
8. Test in production
```

**Before Creating ANY New Page**:
```
1. Build the page with proper auth checks
2. Update php/_auth.php → getDefaultAllowedPages()
3. Update architecture_map.php with full metadata
4. Test access with all relevant roles
5. Update navigation (php/_navbar.php) if needed
6. Document in project.md
7. Copy all files to production
```

**Safe Patterns**:
```php
// Database connection:
require_once __DIR__ . '/php/db_connect.php';
$pdo = get_pdo();

// API endpoint start:
<?php
declare(strict_types=1);
header('Content-Type: application/json');
require_once __DIR__ . '/_auth.php';
auth_require_login(true);

// SQL query:
$sql = 'SELECT * FROM students WHERE year_level = :year';
$stmt = $pdo->prepare($sql);
$stmt->execute([':year' => $year]);
$results = $stmt->fetchAll();

// JavaScript namespace:
const { escapeHtml } = window.dmportal;

// Modal structure:
<div class="modal" aria-hidden="true">
  <div class="modal-backdrop"></div>
  <div class="modal-card">...</div>
</div>
```

**When Stuck**:
```
1. Check this "Common Mistakes" section
2. Search codebase for similar working code
3. Read error logs (browser console + Apache error.log)
4. Verify column names with DESCRIBE
5. Test the original working code first
6. Ask for help with specific error message
```

---

**Last Updated**: November 2026  
**Maintainer**: Review and update this section whenever a new recurring mistake is identified.

