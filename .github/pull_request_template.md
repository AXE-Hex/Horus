# Summary

<!-- What changed? Keep this concise and specific. -->

## Why

<!-- Why is this change necessary? Link the relevant issue/goal when applicable. -->

## Scope

- [ ] Flutter / UI
- [ ] Application / domain logic
- [ ] Supabase / database
- [ ] RLS / RBAC / security
- [ ] Storage
- [ ] CI/CD / tooling
- [ ] Documentation
- [ ] Other

## Validation

<!-- Check only what was actually run. -->

- [ ] Formatting passed
- [ ] `flutter analyze` passed
- [ ] `dart run custom_lint` passed
- [ ] Flutter tests passed
- [ ] Database tests passed
- [ ] Database lint passed
- [ ] Relevant build completed
- [ ] Manual verification completed

### Commands / evidence

```text
Add the exact commands run and relevant result summary here.
```

## Security impact

- [ ] No security-sensitive behavior changed
- [ ] Authorization / permissions changed
- [ ] RLS / RBAC changed
- [ ] Authentication / session behavior changed
- [ ] Storage access changed
- [ ] Secrets / environment configuration changed

<!-- Explain every checked security-sensitive item. -->

## Database impact

- [ ] No database change
- [ ] Forward migration added
- [ ] RPC / function changed
- [ ] Trigger changed
- [ ] Index / constraint changed
- [ ] RLS policy changed
- [ ] Seed / local fixture changed

<!-- Describe migration order, compatibility, and rollback/forward-fix considerations when applicable. -->

## UI evidence

<!-- Add screenshots/video only when the change affects UI. Do not include private data or secrets. -->

## Documentation

- [ ] Documentation is unchanged
- [ ] README updated
- [ ] PROJECT_GOALS updated
- [ ] Architecture / contract docs updated
- [ ] SECURITY documentation updated

## Final checklist

- [ ] The change follows `AGENTS.md`
- [ ] No generated files were edited by hand
- [ ] No production secrets or private credentials were committed
- [ ] No client-side code is being trusted for backend authorization
- [ ] The implementation does not claim unverified test/build results
- [ ] Temporary debugging code/logging was removed or intentionally retained
