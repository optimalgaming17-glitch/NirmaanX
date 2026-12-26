# NirmaanX Module Integration Guide

## Integration principles
- Each feature branch owns a bounded vertical slice: Web Forms UI + code-behind + BLL + DAL + Models as needed.
- Shared contracts are agreed before implementation; avoid one module directly depending on another module's page code-behind.
- BLL methods should accept IDs/models and return typed results; DAL owns SQL.
- Use the shared authenticated user ID and role APIs approved by Harsh. Do not duplicate session keys in modules.
- All access decisions are server-side.

## Key cross-module dependencies
1. School Management creates/maintains schools and membership. Requirements submission depends on a valid SchoolID and the agreed approved-school policy.
2. Requirements module creates Draft/Submitted requirements and initial status history. Verification module consumes submitted requirements.
3. Verification/Authority module records verification, priority assessment, assignment and downstream support commitments.
4. Activities and progress updates represent implementation after assignment/support.
5. Impact records close the loop with beneficiary and outcome evidence.
6. Notifications and audit logs are shared cross-cutting capabilities; use one approved service/interface rather than direct duplicated SQL scattered across pages.

## Status transition ownership
Before parallel implementation, Harsh + Friend 2 + Friend 3 must agree a status transition matrix from the CHECK constraints in `09_Requirements.sql` and `11_RequirementStatusHistory.sql`. Define allowed old→new transitions, permitted roles, required remarks/evidence, transaction behavior, and history/audit writes. Database CHECK constraints only validate allowed values, not business transition legality.

## Upload handling
`RequirementEvidence` stores file metadata/path. Implement server-side size/type validation, generated filenames, safe storage paths, access checks on download, and avoid executable upload directories. Never expose arbitrary physical paths.

## Pull request integration order (suggested)
1. Harsh: stable session/role APIs and shared navigation contracts.
2. Friend 1: school registration/profile/membership.
3. Friend 2: facility assessment and requirement draft/submit/evidence.
4. Friend 3: verification, prioritization, assignment, support, activities/progress/impact.
5. Harsh coordinates cross-module notifications, audit trail, dashboards and end-to-end integration.

## Integration test scenarios
- Anonymous user cannot open any protected module page or call state-changing handlers.
- User with wrong role is denied even when URL is entered manually.
- School Representative can access only schools they are authorized to manage.
- Requirement submission is linked to an authorized school/member and correct submitting user.
- Verifier can only process eligible submitted requirements and every decision creates status history.
- Assignment/support actions validate target and role; state/history changes are atomic.
- Evidence uploads reject unsafe types/oversized files and unauthorized downloads.
- Logout invalidates session; back-button/cache does not expose protected content.
- Every cross-module workflow works against the integrated shared schema.
