# Developer 4 — Verification, Authority & Support

## Milestone 1: Verification desk
Branch `feature/admin-support` on the personal fork, from the actual upstream branch baseline/master commit 45f9763075dc79e853dc10e552d3fb8171c60f81. The supplied ZIP's 162 files matched that commit exactly. Developer 3's work remains separately in draft PR #3.

### Files
- Models/VerificationSupportModels.cs, DAL/VerificationSupportDAL.cs, BLL/VerificationSupportBLL.cs.
- Pages/AdminSupport/VerificationModulePage.cs.
- Pages/AdminSupport/VerificationQueue.aspx and VerificationDetails.aspx, with code-behind/designer.
- Approved additive NirmaanX.Web.csproj entries. Preserve Developer 3 entries when integrating; do not replace the existing project wholesale.
- No schema, shared authentication, master page, common CSS, or Developer 3 source changes.

### Status/access contract
- Only authenticated users with an active database Verifier role may read eligible submissions of approved schools, and each query/transition rechecks the active role.
- Queue: Submitted and UnderReview. Start review changes Submitted to UnderReview. Only UnderReview can transition to Verified, Rejected, ClarificationRequested. No verifier allocation exists in schema; eligible active verifiers share the queue. No drafts or withdrawn requirements.
- Rejection/clarification requires remarks. Review start, decision record (where applicable), status history and audit entry write atomically with expected state + RowVersion. Scoped audit insertion approved for this module; consolidate behind shared service when lead provides a compatible transactional API.
- Existing requirement evidence storage contract: UUID-like lowercase hex key + .jpg/.png/.pdf under App_Data/RequirementEvidence. Active metadata tied to the specific eligible requirement and active database role; do not expose storage paths. Download only as attachment. No uploads here.
- ClarificationRequested is recorded but school-side clarification/resubmission is **not implemented** by this milestone. Do not change Developer 3 code independently; agree resubmission behavior before production.
- Notification API and shared auth/login/navigation integration pending. No notification service or shared API invented.

### Windows acceptance test
1. Combine this module with Developer 3 in a separate local test copy. Keep local Web.config and login setup. Ensure both sets of csproj entries exist, all 21 table scripts installed, and sign in as a synthetic active Verifier (shared session integration pending).
2. Create & submit a synthetic requirement as authorized school representative. Switch account to verifier; open /Pages/AdminSupport/VerificationQueue.aspx.
3. Confirm Submitted item appears, evidence download works, click Start review; expect UnderReview, exactly one history/audit row for transition, no verification decision yet.
4. Verify; expect Verified, one Verifications row, one additional history/audit row, queue removes it. Check Developer 3 tracking shows same status. Repeat using separate synthetic requests for Reject/Clarification; blank remarks rejected.
5. Wrong role/anonymous/revoked role/other evidence ID/draft/wrong approved-school state must deny. Concurrent stale RowVersion from two tabs cannot write a second decision. Check transaction rollback on write failure.
6. Build + runtime evidence pending. Code reviewed statically only; no SQL Server or Windows runtime available here.

### Remaining workflows (milestones 2–5)
Five additional Web Forms pages, each with code-behind/designer, plus DownstreamWorkflowModels, DownstreamWorkflowBLL, DownstreamWorkflowDAL and DownstreamWorkflowPage. All 29 application files explicitly registered; no DDL modifications.

- `PriorityAssessment.aspx` (Verifier): Verified → Prioritized, five scores 0–20, SQL-computed TotalScore/PriorityLevel. Priority record, history, audit and requirement status atomic.
- `AuthorityAssignments.aspx` (Administrator, Authority Representative): admin creates/toggles mapping for selected requirement category/district; assigns to an explicitly selected active Authority Representative. Prioritized → Assigned; assigned representative alone accepts, then starts (Assigned → InProgress). Admin can cancel before work starts with a reason (Assigned → Prioritized); authority finishes assignment only after activities resolved. Shared mapping is not a user-to-district credential, so explicit user assignment is required. Admin-only mapping changes.
- `SupportCommitments.aspx` (Supporter, Administrator): synthetic or real support proposals for verified onward requirements, exact DDL support types. Supporter views only own commitments; admin accepts/rejects; supporter starts/fulfills; cancellation requires reason. No payment processing, no requirement status transitions by supporters.
- `ImplementationProgress.aspx` (Administrator, assigned Authority Representative): create activity for active assignment; update progress monotonically 0–100 (100 completes), optional validated JPG/PNG/PDF evidence up to 2 MiB under App_Data/ProgressEvidence. Hold/resume/cancel as permitted. Evidence download scoped to requirement, active role and assigned activity. Signatures are not malware scanning; deployment scanning/storage/orphan reconciliation still required.
- `ImpactRecords.aspx` (Administrator, assigned Authority Representative): admin completes only when at least one completed assignment and activity exist, no open assignments/activities or accepted/in-progress support. After completion, record positive beneficiary count and actual completion date/outcomes, optionally link a completed activity of the same requirement. Admin closes only once at least one impact exists. No summation of possibly overlapping beneficiary reports.

All lifecycle writes use one requirement row lock, expected RowVersion, active-role checks, same transaction with history/audit. Other workflow writes use scoped IDs and audit. Explicit transitions are conservative proposed team policy; approve final matrix before release. Clarification resubmission and notifications remain pending shared coordination, not fabricated. Active roles and authorization rechecked in SQL. Each workflow uses its own protected page; wrong role denied.

### Consolidated test route
1. School representative creates and submits a test requirement, uploads evidence.
2. Active verifier visits VerificationQueue.aspx, starts and verifies it; opens PriorityAssessment.aspx, scores 5 factors (e.g. 18, 17, 20, 15, 10 -> 80, Critical).
3. Administrator visits AuthorityAssignments.aspx: select requirement; create district/category mapping, select active mapping and synthetic Authority Representative, assign.
4. Authority Representative opens AuthorityAssignments.aspx: accept assignment, start implementation. Open ImplementationProgress.aspx: create activity, select it, save 40% then 100% with valid evidence, download it; return to AuthorityAssignments.aspx, finish assignment.
5. Supporter opens SupportCommitments.aspx: propose support. Admin accepts; supporter starts and fulfills. Ensure this is done before requirement completion.
6. Admin opens ImpactRecords.aspx: mark requirement completed, record beneficiaries and outcomes, close. School Representative tracking must show Closed. Verify all eight workflow tables + history + audit.
7. Negative tests: wrong role, inactive role, different authority/commitment/requirement IDs, invalid input, stale versions, backwards progress, invalid file, close before impact, no completion while activities open. No live build/SQL verification performed here; run on Windows.

### Remaining integration gates
Shared auth/logout/navigation, role-specific routing, notifications, clarification/resubmission and full regression/test evidence; no production release claim. Master and Developer 3 PR untouched.
