# UI-A1 Authentication Flow

```text
Splash / startup resolver
├── No session → Welcome
│   ├── Existing account → Login → app destination
│   ├── Get started → onboarding preferences → sign-in journey
│   └── Guest access → Guest registration → least-privilege guest session
├── Valid session → resolve profile, active status, roles and permissions
│   ├── Valid authorized account → primary app shell
│   ├── No active role/permission → Access Pending
│   ├── inactive/banned account → existing guarded resolution/error path
│   └── missing/incomplete profile → existing recovery/guard path
└── Recovery → Forgot Password
    ├── Online request
    └── Student Affairs recovery guidance
```

AUTH-020 remains sign-in; AUTH-018 recovery; AUTH-019 guest registration; AUTH-017 access pending; WELC-059 welcome; SPLA-056 startup. ONBO-038/040/042 currently collect language/style/theme selections; they are preferences, not proof of required account onboarding. Preserve current sequencing and persisted local settings until a future product decision changes the flow. The guest registration route is currently an orphan from normal UI; add an entry only if approved and preserve least privilege.

Supabase Auth remains identity/session authority. Existing role/permission resolution, active/banned account handling, missing-profile handling, permission loading and route guards must be preserved. A screen becoming visible before authorization finishes is not allowed. A deep link must await the same resolution as normal launch. Authentication success alone does not mean a role has access to protected data. No historical user-admin feature is included.
