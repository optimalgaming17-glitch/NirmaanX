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

### Pending
Milestones 2–5: priority assessment, authority mapping & assignment, support commitments, activities/progress updates & impact, as well as team-wide transition/permission matrix, notification API and final integration tests. DDL filenames and computed priority values preserved.
