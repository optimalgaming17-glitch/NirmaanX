# Team Module Ownership

Four developers are technically capable in C#, ASP.NET Web Forms, SQL Server and HTML/CSS. Assign end-to-end vertical modules so each person can deliver UI + BLL + DAL + tests, while shared foundations remain controlled by the lead.

| Developer | Ownership | Main tables | Branch | Primary deliverables |
|---|---|---|---|---|
| Harsh (Lead) | Core, authentication, authorization, shared shell and integration | Roles, Users, UserRoles, Notifications/AuditLogs shared conventions | `feature/harsh-core-auth` | Login/session/role access, shared master/navigation, integration review, release readiness |
| Friend 1 | School Management | Schools, SchoolMembers, SchoolApprovalHistory | `feature/school-management` | School registration, profile, membership, approval workflow screens and services |
| Friend 2 | Infrastructure Requirements | RequirementCategories, FacilityAssessments, Requirements, RequirementEvidence, RequirementStatusHistory | `feature/infrastructure-requirements` | Facility assessment, draft/submit requirement, evidence upload, tracking/history |
| Friend 3 | Verification, Authority and Support workflow | Verifications, PriorityAssessments, AuthorityMappings, RequirementAssignments, SupportCommitments, Activities, ProgressUpdates, ImpactRecords | `feature/verification-support` | Verify/prioritize/assign requirements, support commitments, progress and impact workflows |

## Shared ownership / restrictions
- Harsh owns review and integration of `Site.Master`, `Web.config`, `Global.asax`, `DatabaseHelper.cs`, `PasswordHelper.cs`, `SessionHelper.cs`, `ProtectedPage.cs`, shared CSS, routing and common authentication.
- `Notifications` and `AuditLogs` are shared services. Other developers may request integration methods but must not independently change their schema or shared implementation.
- Friend 3 owns workflow UI for verification/authority/support but must not change core role definitions or authentication.
- No developer changes database schema independently. Submit proposed changes to Harsh with rationale, DDL, rollback plan and affected modules.
- Avoid simultaneous edits to `.csproj`, `Web.config`, `Site.Master`, shared CSS and shared helpers.

## Module contracts
- School module exposes stable methods/pages for school lookup and membership; requirements module consumes school IDs and approved-school state through documented BLL/DAL interfaces.
- Requirements module owns requirement submission and status history creation for submission/draft transitions; verifier/authority module owns subsequent verification, prioritization, assignment and support transitions. Agree a single status transition service/interface before both sides implement conflicting updates.
- Friend 3 must coordinate with Friend 2 on status transitions and evidence visibility.
- Harsh defines shared session/role helper APIs and route names before other modules build protected pages.

## Definition of done
A module is complete only when: build succeeds; server-side validation/authorization works; database operations are parameterized; positive/negative tests pass; responsive UI is reviewed; no unrelated files changed; docs and PR are updated; Harsh approves merge.
