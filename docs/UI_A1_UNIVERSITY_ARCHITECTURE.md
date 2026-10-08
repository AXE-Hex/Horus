# UI-A1 University Architecture

University replaces the practical web-portal need with grouped services and workflows. Its hierarchy is service/task-first rather than role-first. Management is a capability within a service, not a dashboard.

```text
University
├── Academic
│   ├── Registration
│   ├── Academic records
│   │   ├── Transcript
│   │   ├── Results / subject analysis
│   │   ├── Progress / degree action plan
│   │   └── Specialization projects
│   ├── Timetable
│   └── Exam schedule
├── Services
│   ├── Finance
│   │   ├── Invoices
│   │   └── Payment presentation (submission stays disabled until backend exists)
│   ├── Advising
│   │   ├── Advisor assignment
│   │   └── Registration approval
│   ├── Colleges and departments
│   ├── Academic directory / staff
│   ├── Library, dorm and campus/security services where present and role-scoped
│   └── Institutional support
└── Operations (only when capability and scope allow)
    ├── Schedule builder / registration windows
    ├── Registrar workflows
    ├── Academic/grade review and publishing when current workflow exists
    └── College/department-scoped operational work
```

## Current mappings

RegistrationScreen (ENRO-026) remains an explicit workflow. Invoices and Payment (ENRO-024/025) are nested in Finance. Student record screens ACAD-001/002/007/015/016 remain under Academic records. Global timetable/exams (ACAD-005/006) are academic services. Schedule builder (ACAD-013) is operations. Advisor assignment/approval (ENRO-022/023) are Advising/Operations. College and department directory screens (COLL-021 and ONBO-033–037) are a nested directory. Specialization projects (ACAD-014) is preserved despite its confirmed orphan route.

## Management access and scope

Rector, dean, department head, assistant HOD, academic coordinator, registrar, advisor, professor, lecturer, TA, librarian, dorm supervisor, and security officer workflows are placed by the underlying task. Existing 21-role/30-permission/156-grant contracts in local A0C are unchanged. Placement does not grant capability; route permission, action permission and backend data scope remain distinct.

## Not a giant icon grid

The landing level should expose a small number of named service groups, relevant current tasks and recent/in-progress items where backed by real data. Deep catalog navigation is hierarchical. Operations are discoverable through the owning service and capability-aware entry points, not a separate Management destination. Avoid inventing service screens where current inventory only has static informational support contacts.
