# Test Plan: <Feature Name>

Spec: `docs/specs/<feature>/spec.md`

## 1. Acceptance Criteria Mapping
| Criterion | Layer (Unit / Widget / Integration / Manual) | Target file / check |
|---|---|---|
| <AC-1> | | |
| <AC-2> | | |

## 2. Automated Targets
- **Unit:** Cubits (all transitions + `Failure` paths), repositories (fake data sources), use cases, validators, mappers.
- **Widget:** View states (`loading`, `empty`, `error` + retry, `offline`, `content`), interactions, RTL locale, large text scale, a11y guidelines.
- **Integration (device/emulator):** <critical user journey only, or "None">

## 3. Manual Checklist (developer on real device)
- [ ] Android phone (small + large) and iOS if shipped
- [ ] Light and dark theme (if shipped)
- [ ] Each shipped language, including RTL
- [ ] System text scale at maximum
- [ ] Offline / airplane mode; slow and flaky network
- [ ] App backgrounded and resumed mid-flow; rotation if supported
- [ ] Permissions: granted, denied, permanently denied
- [ ] First install vs upgrade from previous version (migrations)
- [ ] Screen reader pass on new views
- [ ] Compare with Figma; take documentation screenshots of every state, dialog, and automation
