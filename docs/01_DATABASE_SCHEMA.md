# NirmaanX — Database Schema Inventory

**Source:** SQL scripts inside the uploaded ZIP under `Database/`. This is a table inventory, not a replacement for the full DDL. The `.sql` files are authoritative for columns, data types, constraints, indexes, defaults and foreign keys. Inspect the exact DDL before writing DAL code.

## Table inventory

| # | Table | Source script | Primary module/use |
|---:|---|---|---|
| 1 | `dbo.Roles` | `01_Roles.sql` | Core identity and access |
| 2 | `dbo.Users` | `02_Users.sql` | Core identity and access |
| 3 | `dbo.UserRoles` | `03_UserRoles.sql` | Core identity and access |
| 4 | `dbo.Schools` | `04_Schools.sql` | School Management |
| 5 | `dbo.SchoolMembers` | `05_SchoolMembers.sql` | School Management |
| 6 | `dbo.SchoolApprovalHistory` | `06_SchoolApprovalHistory.sql` | School Management |
| 7 | `dbo.RequirementCategories` | `07_RequirementCategories.sql` | Requirements / shared reference data |
| 8 | `dbo.FacilityAssessments` | `08_FacilityAssessments.sql` | Requirements / facility assessment |
| 9 | `dbo.Requirements` | `09_Requirements.sql` | Requirements workflow |
| 10 | `dbo.RequirementEvidence` | `10_RequirementEvidence.sql` | Requirements / evidence |
| 11 | `dbo.RequirementStatusHistory` | `11_RequirementStatusHistory.sql` | Requirements workflow |
| 12 | `dbo.Verifications` | `12_Verifications.sql` | Verification |
| 13 | `dbo.PriorityAssessments` | `13_PriorityAssessments..sql` | Verification / prioritization |
| 14 | `dbo.AuthorityMappings` | `14_AuthorityMappings.sql` | Authority coordination |
| 15 | `dbo.RequirementAssignments` | `15_RequirementAssignments.sql` | Authority / assignment workflow |
| 16 | `dbo.SupportCommitments` | `16_SupportCommitments.sql` | Support coordination |
| 17 | `dbo.Activities` | `17_Activities.sql` | Implementation tracking |
| 18 | `dbo.ProgressUpdates` | `18_ProgressUpdates.sql` | Implementation tracking |
| 19 | `dbo.ImpactRecords` | `19_ImpactRecords.sql` | Impact reporting |
| 20 | `dbo.Notifications` | `20_Notifications.sql` | Shared notifications |
| 21 | `dbo.AuditLogs` | `21_AuditLogs.sql` | Shared audit trail |

## Important relationships visible in the DDL
- `UserRoles` joins `Users` and `Roles`; it enforces unique `(UserID, RoleID)`.
- `SchoolMembers` joins `Schools` and `Users`; unique `(SchoolID, UserID)`.
- `SchoolApprovalHistory` references `Schools` and reviewer `Users`.
- `FacilityAssessments` references `Schools` and assessing `Users`.
- `Requirements` references `Schools`, `RequirementCategories`, and submitting `Users`.
- `RequirementEvidence` and `RequirementStatusHistory` reference `Requirements` and `Users`.
- `Verifications` and `PriorityAssessments` reference `Requirements` and the responsible `Users`.
- `AuthorityMappings` maps category and district to department/authority information.
- `RequirementAssignments` connects requirements to authority mappings and/or assigned users.
- `SupportCommitments` references requirements and supporter users.
- `Activities` reference requirements; `ProgressUpdates` reference activities and users; `ImpactRecords` reference requirements, optional activities and recording users.
- `Notifications` reference users. `AuditLogs` optionally reference users.

## Workflow values and constraints to respect
- `Schools.VerificationStatus`: `Pending`, `Approved`, `Rejected`, `ChangesRequested`.
- `Requirements.RequirementStatus`: `Draft`, `Submitted`, `UnderReview`, `ClarificationRequested`, `Verified`, `Rejected`, `Prioritized`, `Assigned`, `InProgress`, `Completed`, `Closed`, `Withdrawn`.
- `Requirements.Severity`: `Low`, `Medium`, `High`, `Critical`.
- `Requirements.Urgency`: `Low`, `Medium`, `High`, `Immediate`.
- `FacilityAssessments.ConditionStatus`: `Good`, `NeedsRepair`, `NonFunctional`, `Unavailable`, `Unsafe`.
- Check each individual DDL script for additional permitted values before implementing status changes.

## Schema safety rules
1. Do not create a table that already exists in these scripts.
2. Do not infer unlisted columns from a feature description.
3. Before coding a query, open the relevant `.sql` file and inspect its complete `CREATE TABLE` block and foreign keys.
4. No schema alteration without Harsh's approval and a reviewed migration script.
5. Use transactions for multi-table state changes (e.g., status + history/audit record).
6. Preserve `ROWVERSION` concurrency columns where present; do not write values into them.
7. Validate file upload size/type/path on the server; never trust client filenames or paths.

## Script inventory note
The archive contains 21 table scripts plus `01_CreateDatabase.sql`. The priority-assessment script filename has a double period: `13_PriorityAssessments..sql`. Preserve its existing name unless the lead approves a rename and updates the project file.
