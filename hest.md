# HORUS | Horus
## Complete Information Architecture for Navigation, Interfaces, and Permissions

> **Document type:** Information Architecture & UI/UX Specification  
> **Scope:** HORUS application — Flutter, and the target HORUS Glass UI/UX design  
> **Status:** The navigation bar order is **approved**; some interface details and policies are **proposed implementation requirements** and should not automatically be considered completed features.  
> **Historical design reference:** October 1, 2026 version (`f7bf9b7`) for selected elements, without restoring its code or reversing fixes in the current project.

---

## Table of Contents

1. [General Principles](#1-general-principles)
2. [Approved Primary Navigation Bar](#2-approved-primary-navigation-bar)
3. [Home — Home / Feed](#3-home--home--feed)
4. [My Workspace — My Workspace](#4-my-workspace--my-workspace)
5. [Courses — Courses](#5-courses--courses)
6. [Colleges — University Directory](#6-colleges--university-directory)
7. [Messages — Messages](#7-messages--messages)
8. [Top App Bar and Account](#8-top-app-bar-and-account)
9. [Desktop, Mobile, and Tablet](#9-desktop-mobile-and-tablet)
10. [Permissions Matrix](#10-permissions-matrix)
11. [Final Screen Map](#11-final-screen-map)
12. [UI/UX Quality Guidelines](#12-uiux-quality-guidelines)
13. [Deferred Requirements and Scope Boundaries](#13-deferred-requirements-and-scope-boundaries)
14. [Acceptance Criteria](#14-acceptance-criteria)

---

## 1. General Principles

- Every feature must have **one clear primary location** within the application; contextual links to it are allowed without creating duplicate versions of the same service.
- **Home** is for news, posts, and announcements, while **Colleges** is strictly for the institutional and academic directory.
- **My Workspace** is the gateway to personal and professional services, and its contents are determined by users' roles, **actual permissions, and data scope**.
- **Courses** is for course-specific content: lectures, files, assignments, course announcements, and groups.
- **Messages** is the unified entry point for communications, including conversations associated with courses and groups.
- **Account, Settings, and Notifications** belong in the Top App Bar; no sixth destination should be added to the bottom navigation bar for them.
- Features are accessible based on **role + permission + assignment scope**, not job titles alone.
- Existing data and functionality must be preserved during migration; production logic must not be replaced with mock data from the HTML prototype.

### Decision Statuses in This Document

| Status | Meaning |
|---|---|
| **Approved** | A decision has been explicitly agreed upon, particularly the order of the five primary destinations. |
| **Target** | A desired visual design or organization for migration to Flutter, requiring implementation and testing. |
| **Permission-gated** | An element is displayed or enabled only when the relevant permission and scope are granted. |
| **Pending** | Responsibilities, business rules, or integrations that have not yet received final approval. |

---

## 2. Approved Primary Navigation Bar

**Official order from right to left (RTL):**

1. **Home** — `Home / Feed` — house icon.
2. **My Workspace** — `My Workspace` — dashboard icon.
3. **Courses** — `Courses` — book icon.
4. **Colleges** — `University Directory` — university icon.
5. **Messages** — `Messages` — chat icon.

| No. | Section | Primary Purpose | Visibility |
|---|---|---|---|
| 01 | Home | University posts and announcements | Everyone, according to each post's intended audience |
| 02 | My Workspace | User dashboard and services based on their roles | Signed-in users, subject to permissions |
| 03 | Courses | Courses and related content | Students, academic staff, and other authorized roles |
| 04 | Colleges | Directory of universities, colleges, departments, and academic staff | Publicly accessible subject to the data disclosure policy |
| 05 | Messages | Private, group, and academic conversations | Authorized users |

**Visitor state:** Only public destinations are shown (at minimum, Home and Colleges when permitted), and **Sign In** appears in the Top App Bar. Visitors must not see My Workspace or protected conversations.

**Multi-role users:** The primary destinations retain the approved order above. My Workspace contains multiple sub-workspaces or a clear workspace switcher for users holding multiple roles; merely switching the display must not grant additional permissions.

---

## 3. Home — Home / Feed

**Purpose:** A platform for posts, news, and official announcements within the university community.

### 3.1 Home Screen Elements

| Element | Content / Behavior |
|---|---|
| Page header | Home title and links to search and filtering as needed |
| Pinned announcements | Important pinned news or alerts |
| Posts | An updating list sorted chronologically or according to an approved ranking policy |
| Content filters | University, college, department, course, and group (subject to membership and permissions) |
| Post card | Author's picture, name, role, publication date, and title/content |
| Media | Images, video, PDFs, files, and links, with appropriate previews |
| Interactions | Comments, reactions, and sharing where supported by policies and existing functionality |
| Post details | Full content, comments, and attachments |
| Screen states | Loading, no posts, error, and retry |

### 3.2 Creating Posts

- **Student:** Can read permitted posts; the Create Post button must not be displayed.
- **Visitor:** Can read public posts only and cannot publish.
- **Professor / Teaching Assistant / Academic Advisor / Administration:** May create posts **only with an actual publishing permission** and for an authorized audience.
- The author specifies the **target audience**: university, college, department, course, group, or another audience allowed by policy.
- Permission is verified when **displaying the button, opening the page, and submitting the request**, with enforcement on the server and in the database.
- A course- or group-specific announcement may also appear in Home for its intended audience without creating two independent stored copies of the announcement.

### 3.3 Subscreens

- Post details.
- Comments and reactions.
- Media and attachment preview.
- Create/edit post, **authorized users only**.
- Search/filtering.

---

## 4. My Workspace — My Workspace

**Purpose:** The user's service center. Content varies by role while maintaining a consistent navigation concept.

### 4.1 My Workspace — Student

**Dashboard contents:**

- Brief welcome with student information: college, department, year/level, main group, and subsection, when available.
- Compact university ID card or a shortcut to it.
- GPA/academic progress **if the data is available and the user is authorized to see it**.
- Next lecture or section, including its room and time.
- Attendance and absence summary.
- Important deadlines: exam, quiz, assignment submission, or academic alert.
- Financial dues or registration requests requiring action, subject to permission.
- Hide areas that lack displayable data instead of showing unhelpful empty cards.

#### Student Subscreens

| Screen | Contents |
|---|---|
| Student Dashboard | Academic and financial overview, alerts, and quick actions |
| Class Timetable | Weekly timetable of lectures, sections, and labs, including day, time, room, instructor, and group |
| Attendance and Absence | Attendance rate and session, absence, and lateness records by course |
| Academic Registration | Semester, courses, group, subsection, application review, and application status |
| Academic Transcript | Past semesters, credits, grades, semester GPA, and cumulative GPA |
| Academic Progress | Earned and remaining credits, degree plan, and requirements |
| Results | Officially published and approved results only |
| Exam Timetable | Subject, date, time, and room where verified data is available |
| Invoices | Invoices, dues, and payment status |
| Payments | Payment history, receipts, and genuinely available payment options |
| Digital ID | Animated front/back card containing only authorized data |
| Academic Advisor | Advisor's name, photo, department, office, and available contact method |
| Academic Requests | Requests, statuses, and responses |
| Academic Alerts | Personal events, deadlines, and notifications |

#### Class Timetable Design

- A clear weekly view, with the option to switch to a day or list view on mobile.
- Each session shows the course name, session type (lecture/section/lab), time, room, instructor, and group/subsection.
- Use the **Universe** experience as a reference, while reviewing its actual components before claiming that the design matches it.
- Follow actual registered timetable data; times and rooms must not be invented.

#### Digital ID

- A refined glass design with clear placement for the photo, name, and student ID number.
- Show the college, department, and authorized information, as well as advisor details when their display has been approved.
- Flip the card by swiping or tapping (Front/Back), using subtle animation and a reduced-motion alternative.
- Do not expose unauthorized sensitive data or treat an animation as a means of identity verification.

### 4.2 My Workspace — Professor / Faculty Member

**Dashboard:** Name, department, college, upcoming lectures, assigned courses and groups, alerts, and quick actions.

| Screen | Content |
|---|---|
| Teaching Dashboard | Statistics, events, and assigned courses and groups |
| My Courses | Courses the professor actually teaches |
| My Groups | Assigned groups (e.g., A, B, I, and J) |
| Group Management | Students, lectures, announcements, files, assignments, and attendance |
| Timetable | Lecture times, rooms, and groups |
| Attendance and Absence | Create/open attendance sessions for authorized groups |
| Teaching Materials | Add references, lectures, and files to courses or groups |
| Assignments | Description, attachments, due date, and submission review as permitted |
| Announcements | Announcements for a course, group, or specified audience |
| Teaching Teams | Teaching assistants and faculty members participating in the course |
| Students | Students assigned within the professor's courses and groups |
| Grades | **Pending:** Requires approval of permissions, assessment rules, and publication rules |

#### Inside a Group

**Proposed tabs:** Overview · Students · Lectures · Announcements · Files · Assignments · Attendance · Settings.

**Creating a Group and Adding Students in Bulk:**

1. Create a group and specify the course, group type, and scope.
2. Select the main group and subsection if required.
3. Display eligible students within the assignment scope.
4. Search, filter, and select multiple students at once.
5. Perform **Add to Group** after reviewing the number selected.
6. Show the outcome of the operation and the reasons for any individual failures, without duplicating existing memberships.

> Example: Fifty students may be selected and added in a single action if capacity, data validity, and permissions allow it. Real backend support is required to prevent over-capacity enrollment or adding ineligible students.

#### Professor Attendance Workflow

1. Select the course.
2. Select the assigned group.
3. Select the session, date, and time.
4. Open the attendance interface (name/ID list or scanning, according to an approved policy).
5. Save present/absent/late statuses with appropriate permissions and auditability.

> A Scanner button alone does not constitute a secure attendance feature; scanning requires a verification policy, backend implementation, and anti-tampering controls.

### 4.3 My Workspace — Teaching Assistant / Academic Teaching Assistant

| Screen | Content |
|---|---|
| Teaching Assistant Dashboard | Upcoming sections and labs, and assigned groups |
| My Courses | Courses in which the teaching assistant participates |
| Section Groups | Assigned subsections such as I2, I3, and B1 |
| Labs | Rooms, times, and practical activities |
| Timetable | The same weekly design, with the assistant's own sessions |
| Attendance | Manage attendance for authorized sessions |
| Files | Worksheets, section notes, and lab files |
| Assignments | Practical assignments and deadlines |
| Announcements | Announcements for assigned subsections/groups |
| Students | Students associated with each subsection, within the permitted scope |

**Organizational rule:** `I` may represent a main group, while `I2` is one of its subsections; the UI must reflect the relationship between main groups and subsections rather than treating each as an unrelated text label.

### 4.4 My Workspace — Academic Advisor

| Screen | Content |
|---|---|
| Advising Dashboard | Assigned students, pending requests, and follow-ups |
| Advising Groups | Groups consisting of assigned advisees |
| Student List | Search, sorting, filtering, and bulk addition when permitted |
| Student Academic Profile | Information the advisor is authorized to access |
| Registration Review | Student requests and approval/rejection when delegated |
| Performance Monitoring | Academic progress and cases requiring follow-up |
| Advising Notes | Follow-up records subject to restricted access |
| Communication | Message assigned students |
| Timetable | Meetings and appointments, if data is available |

**Scope restriction:** An advisor does not automatically see all university students; access is limited to assigned students and the advising policy.

### 4.5 My Workspace — Academic Administration

Possible functions are provided according to the **permissions of the dean, department head, registration officer, or delegated employee**.

| Screen | Content |
|---|---|
| Academic Administration Dashboard | Indicators and events within the user's administrative scope |
| College Management | College departments, programs, and services |
| Department Management | Department members, courses, and teaching assignments |
| Teaching Assignments | Courses, groups, professors, and teaching assistants |
| Registration Review | Requests, approvals, rejections, and history |
| Advising Management | Assign or reassign academic advisors when authorized |
| Group Monitoring | Groups, sessions, and timetables |
| Schedule Builder | **Pending:** The responsible authority and approval procedure have not been finalized |
| Reports | Reports according to delegation and data scope |
| Official Announcements | Publish announcements to an approved audience |

**Administrative separation:** IT or Super Admin tools for managing the platform must not be automatically mixed into the everyday Academic Administration Dashboard.

---

## 5. Courses — Courses

**Purpose:** A unified course learning workspace that displays registered or assigned courses based on the user.

### 5.1 Course List

- **My Courses:** Courses in which a student is enrolled or to which a faculty member is assigned.
- **Available Courses:** Displayed only when permission to browse them exists.
- Search by course code or name.
- Filters: semester, level, department, and status (according to project data).
- Course cards containing the name, code, credit hours, instructor, and status when available.
- Clear empty-list, error, and loading states.

### 5.2 Course Detail Page

| Internal Section | Contents |
|---|---|
| Overview | Course information, teaching staff, and latest updates |
| Lectures | Lecture sessions and materials |
| Sections and Labs | Practical materials and associated groups |
| Announcements | Course announcements delivered to the defined audience |
| Files | PDFs, images, presentations, references, and attachments |
| Assignments | Tasks, submissions, deadlines, and statuses |
| My Groups | Assigned or registered groups and subsections |
| Attendance | Course-specific attendance sessions and statuses |
| Assessments and Grades | Results authorized for display after publication rules are approved |
| Course Timetable | Weekly sessions for the course |
| Conversations | Navigation to the related conversation under Messages |

**No-duplication rule:** The course may link to its conversation, but the Messages system must remain the single source of that conversation.

---

## 6. Colleges — University Directory

**Purpose:** An institutional and academic information directory, not a space for registration, invoices, or student services.

### 6.1 Browsing Journey

`University → Colleges → College Page → Department / Faculty Member / Program`

- Where the database contains more than one university, the journey begins with selecting a university.
- Colleges appear as illustrated cards showing the name, image, and college badge/icon if available.
- Selecting a college card opens its dedicated details page.
- Use verified images or clearly labeled placeholders; do not misattribute a photo to the wrong building or person.

### 6.2 College Details Page (Required Order)

1. Main college image.
2. College name and logo, if available.
3. Overview of the college.
4. **Dean of the College:** Photo, name, specialization, and office location.
5. **Department Heads:** Names, roles, photographs, and profile links.
6. **Faculty Members:** Photo cards, specializations, and positions.
7. **Academic Departments.**
8. Programs and specializations.
9. Contact information, buildings, and offices, if verified and available.

### 6.3 Faculty Member Academic Profile

| Field | Details |
|---|---|
| Photo | Profile photo or placeholder icon |
| Professional identity | Name, academic rank, and position |
| Affiliation | University, college, and department |
| Specialization | Academic and research areas |
| Biography | Brief professional introduction |
| Office | Building, floor, and room number, where accurate information is available |
| Student Actions | Messaging and viewing assigned courses **if the user is an authenticated and authorized student**, according to the intended policy |

- A **visitor** can see permitted public information, without messaging or protected course-action buttons.
- Mock office room numbers in the prototype remain preview data and must not be published as factual information.
- Existing and missing colleges must be checked against an official university source before their final number is approved.

---

## 7. Messages — Messages

**Purpose:** One location for private, group, and course-related conversations.

| Screen | Content |
|---|---|
| Conversation List | Name, photo, latest message, time, and unread count |
| Private Conversation | Messages, attachments, and authorized media |
| Group Conversation | Participants, messages, and files |
| Course Conversations | Dedicated course or group conversations where associations are supported |
| Search | Available people, groups, and conversations |
| Conversation Details | Participants, shared files, and information |
| Start Conversation | According to messaging and membership policy |
| Conversation Settings | Notifications, muting, and leaving, according to permission |

- **Desktop:** Conversation list next to the open conversation (two-pane layout).
- **Mobile:** A conversation list followed by a standalone, full-screen conversation view.
- A group conversation must not be shown to someone who is neither a member nor otherwise authorized to access it.

---

## 8. Top App Bar and Account

### 8.1 Top App Bar

| Element | Function |
|---|---|
| HORUS Logo | Clear identity and a Home link where appropriate |
| Page Title | Identifies the user's current location within the application |
| Search | Displayed where useful search functionality exists |
| Notifications | Alerts the user is authorized to receive |
| Account Picture | Opens the user and settings menu |
| Back | Appears on subpages |
| Actions Menu | Page-specific actions rather than overcrowding the bar |

**Mobile:** Use a compact design that does not display prototype labels in production, while preserving adequate content space.

### 8.2 Account Menu

- Profile.
- Settings.
- Appearance (Light/Dark/System).
- Language.
- Security and privacy.
- Help and support.
- About the application.
- Sign out.

**Note:** Language and appearance settings remain available as later choices; on first use, both are inferred automatically from device settings, in line with the earlier design decision.

---

## 9. Desktop, Mobile, and Tablet

### 9.1 Desktop

- A **collapsible glass-style Sidebar**, rather than placing mobile bottom navigation at the bottom of a desktop screen.
- Includes the five approved primary destinations in order, with subpages of the active workspace visible.
- The selected section and page are clearly distinguished by icon, text, and an active state.
- The main content area uses available screen width; Messages uses two panes, and dashboards take advantage of wider layouts.
- Supports keyboard navigation, visible focus indicators, and breadcrumbs for deeply nested routes.

### 9.2 Mobile

- **Floating Navigation Bar** inspired by the historical version: icon and label, rounded corners, and suitable spacing.
- Preserves the approved destination order and hides unauthorized destinations without leaving empty gaps.
- Subpage content uses its own screen with a clear Back button, instead of squeezing every workspace feature into the navigation bar.
- Allows safe scrolling and avoids overlapping the keyboard or the system navigation indicator.

### 9.3 Tablet

- Use a Navigation Rail or compact Sidebar according to available width.
- Preserve the same routes and permissions, with content layouts adapting to screen width.

---

## 10. Permissions Matrix

> The table below represents the **target visibility and interaction policy**. Every “Yes” remains subject to the user's right to access the relevant data, and every “With permission” requires explicit server-side authorization.

| Feature | Visitor | Student | Professor | Teaching Assistant | Advisor | Academic Administration |
|---|---|---|---|---|---|---|
| View public posts | Yes | Yes | Yes | Yes | Yes | Yes |
| View restricted posts | No | By audience | By audience | By audience | By audience | By audience |
| Create a post | No | No | With permission | With permission | With permission | With permission |
| Student Workspace | No | Own workspace | No | No | No | No |
| Student's registered courses | No | Own courses | Within teaching scope | Within teaching scope | Within advising scope | With permission |
| Groups | No | Own groups | Assigned groups | Assigned groups | Advising groups | Within scope |
| Record session attendance | No | No | With permission | With permission | By delegation | By delegation |
| View student attendance | No | Own record | Assigned groups | Assigned groups | With permission | With permission |
| Review registration | No | No | By delegation | By delegation | With permission | With permission |
| Personal invoices | No | Own invoices | No | No | No | By delegation |
| Add students to a group | No | No | With permission | With permission | With permission | Within scope |
| Assign academic advisors | No | No | Pending | No | Pending | With permission, subject to final decision |
| Build timetables | No | No | Pending | Pending | Pending | Pending |
| Manage grades | No | No | Pending | Pending | Pending | Pending |
| View public faculty academic profile | Yes | Yes | Yes | Yes | Yes | Yes |
| Send a message | No | With permission | With permission | With permission | With permission | With permission |

### Required Security Enforcement

1. Determine roles, permissions, and scope from a trusted source, not from a prototype role switcher.
2. Apply permission-based button and navigation visibility in Flutter.
3. Protect routes against unauthorized direct access.
4. Recheck permissions in server operations and databases (Supabase RLS and appropriate access policies).
5. Test horizontal access controls: prevent users from seeing another advisor's students, another professor's groups, or data from a college outside their responsibilities.
6. Never assume hiding an element is sufficient security.

---

## 11. Final Screen Map

```text
HORUS
├── Home / Feed
│   ├── Posts
│   ├── Pinned Announcements
│   ├── Search and Filters
│   ├── Post Details, Comments, and Attachments
│   └── Create Post [Authorized Users Only]
│
├── My Workspace
│   ├── Student [If User Is a Student]
│   │   ├── Student Dashboard
│   │   ├── Class Timetable
│   │   ├── Attendance and Absence
│   │   ├── Academic Registration
│   │   ├── Academic Transcript and Progress
│   │   ├── Results and Exam Timetable
│   │   ├── Invoices and Payments
│   │   ├── Digital ID
│   │   ├── Academic Advisor
│   │   └── Requests and Alerts
│   │
│   ├── Professor / Faculty [If Authorized]
│   │   ├── Teaching Dashboard
│   │   ├── My Courses and My Groups
│   │   ├── Students and Bulk Addition
│   │   ├── Lectures and Files
│   │   ├── Announcements and Assignments
│   │   ├── Attendance and Absence
│   │   ├── Timetable
│   │   └── Teaching Teams
│   │
│   ├── Teaching Assistant [If Authorized]
│   │   ├── Teaching Assistant Dashboard
│   │   ├── Courses, Sections, and Labs
│   │   ├── Timetable and Attendance
│   │   ├── Files, Assignments, and Announcements
│   │   └── Assigned Students
│   │
│   ├── Academic Advisor [If Authorized]
│   │   ├── Advising Dashboard
│   │   ├── Advising Groups and Students
│   │   ├── Registration Review
│   │   ├── Follow-ups and Notes
│   │   └── Communication
│   │
│   └── Academic Administration [According to Delegation]
│       ├── Administration Dashboard
│       ├── College and Department Management
│       ├── Teaching Assignments
│       ├── Registration Review
│       ├── Advising Management
│       ├── Group Monitoring
│       ├── Reports and Official Announcements
│       └── Schedule Builder [Pending]
│
├── Courses
│   ├── My Courses and Available Courses
│   └── Course Details
│       ├── Overview
│       ├── Lectures
│       ├── Sections and Labs
│       ├── Announcements
│       ├── Files
│       ├── Assignments
│       ├── Groups
│       ├── Attendance
│       ├── Published Assessments
│       ├── Course Timetable
│       └── Linked Conversation
│
├── Colleges / Directory
│   ├── University / University Selection When Needed
│   ├── Illustrated College List
│   └── College Details
│       ├── Overview, Image, and Logo
│       ├── College Dean
│       ├── Department Heads
│       ├── Faculty Members and Their Profiles
│       ├── Departments
│       ├── Programs and Specializations
│       └── Office and Contact Information
│
├── Messages
│   ├── Conversation List and Search
│   ├── Private Conversations
│   ├── Groups
│   ├── Course-linked Conversations
│   ├── Attachments
│   └── Conversation Settings
│
└── Top App Bar
    ├── Search When Needed
    ├── Notifications
    └── Account
        ├── Profile
        ├── Settings, Language, and Appearance
        ├── Security and Privacy
        ├── Help and Support
        ├── About the Application
        └── Sign Out / Visitor Sign In
```

---

## 12. UI/UX Quality Guidelines

### Target Visual Identity

- A **refined, readable glass design**, not glass effects at the expense of legibility.
- An academic identity using subdued navy, blue, and gold, with restrained vibrant accents.
- Reference brand colors:
  - University Navy: `#081C3B`
  - Campus Blue: `#10375F`
  - Heritage Gold: `#D4A849`
  - Golden Ochre: `#90651E`
  - Light Canvas: `#F5F7FB`
  - Dark Canvas: `#071626`
  - White Surface: `#FFFFFF`
  - Deep Surface: `#11253D`
  - Ink: `#142943`
  - Ice: `#EDF4FB`
- Balanced Light/Dark support, with sufficient contrast for text, states, and buttons.
- Consistent dimensions for college and staff images, with appropriate placeholders when photos are unavailable.
- Subtle animations for transitions, cards, and the Digital ID, respecting reduced-motion preferences.

### Screen Guidelines

1. Show the user's most important information at the top of the dashboard.
2. Do not show empty cards or tools that lack data or authorization.
3. Standardize components, spacing, headings, and action placement.
4. Provide an obvious Back path for subpages.
5. Do not duplicate Account and Settings in two different navigation bars without justification.
6. Provide understandable loading, error, empty-data, and retry states.
7. Support Arabic RTL, the other supported languages, numbers, and dates correctly.
8. Do not replace currently working features with illustrative cards that perform no action.

---

## 13. Deferred Requirements and Scope Boundaries

**Items awaiting a final decision:**

- Identify who is authorized to create, review, and approve university timetables.
- Define permissions for entering, reviewing, and publishing grades.
- Approve rules for assigning advisors and transferring students between advisors.
- Define the scanning-based attendance policy: identifier type, session validity, impersonation prevention, and anti-tampering controls.
- Decide which groups professors or teaching assistants may create themselves and which must first be assigned administratively.
- Specify permissions for each faculty-profile action, particularly messaging a professor and viewing their courses.
- Complete college, specialization, position, and office information using official sources rather than prototype examples.

**Important distinction:**

- **UI/UX Migration:** Design screens, components, navigation, and states, and connect them to existing contracts.
- **New Features / Backend Expansion:** Bulk student addition, new groups, scanning-based attendance, audience-specific announcements, or unsupported registration changes. These require separate data analysis, permissions, migrations, and testing.

An element appearing in the HTML prototype does not mean it has been implemented in Flutter or Supabase.

---

## 14. Acceptance Criteria

### Navigation

- [ ] Order: **Home ← My Workspace ← Courses ← Colleges ← Messages**, from right to left.
- [ ] Desktop: A Sidebar suitable for large screens, without a mobile-style bottom navigation bar.
- [ ] Mobile: A floating navigation bar with icons and labels, without overlap with content or keyboard.
- [ ] Account, Settings, and Notifications appear in the Top App Bar.
- [ ] Protected destinations are not displayed to unauthorized users.
- [ ] Internal links, Back navigation, and deep links work without duplication or lost state.

### Workspace Content

- [ ] Home is for posts and news, while Colleges is exclusively an institutional directory.
- [ ] Students see only their own services and data.
- [ ] Professors, teaching assistants, and advisors see **their actually assigned groups or students**.
- [ ] Courses display their content, groups, and files, with a link to the unified conversation.
- [ ] College page order: Overview → Dean → Department Heads → Faculty Members → Departments and Programs.
- [ ] Academic profiles display a photo, specialization, and verified office information, or a clear unavailable state.
- [ ] Create Post is not shown to students or visitors, and the permission is verified on the server.

### Design and Quality

- [ ] A consistent, legible glass design in Light/Dark modes.
- [ ] RTL/LTR support, accessibility, and reduced motion.
- [ ] Digital ID has a flip animation with an appropriate alternative.
- [ ] Weekly timetables are clear for students, professors, and teaching assistants.
- [ ] No existing features are deleted or broken during UI replacement.
- [ ] Prototype data is not used as production truth.
- [ ] UI, navigation, role, permission, and real integration tests pass before migration approval.

---

## Executive Summary

**Explicitly approved:** The order of the five main destinations and a personal workspace that adapts to account permissions, while keeping Colleges as a separate academic directory.  
**Visual target:** Professional, responsive HORUS Glass UI/UX; floating mobile navigation, Desktop Sidebar, modern academic identity, and restrained animation.  
**Requires implementation and testing:** Flutter UI migration, actual data integration, and activation of planned new features.  
**Not finally approved:** Permissions for building timetables, managing grades, and details of some administration and advising duties.

> This document specifies the intended design and organization; it does not establish that any actual changes have been made to GitHub, Flutter, or Supabase.
