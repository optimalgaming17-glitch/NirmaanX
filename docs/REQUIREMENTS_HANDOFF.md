# NirmaanX — Developer 3 infrastructure requirements
Status: source draft prepared against master/feature/requirements baseline commit 45f9763075dc79e853dc10e552d3fb8171c60f81. No Windows build or SQL execution performed. This handoff describes a source-only feature-branch change; integration approval and Windows/SQL testing remain pending.

## Scope
- Facility assessments: create and list per approved school.
- Active requirement-category lookup.
- Create, edit, list and open drafts; transactional Draft -> Submitted with timestamp and exactly one status history row.
- Evidence upload (JPEG/PNG/PDF, maximum 2 MiB, extension/MIME/signature checks, generated storage keys, App_Data storage, authenticated attachment downloads).
- Read-only tracking and status history for all downstream states; no downstream transitions.

No schema edits. Existing scripts 07–11 are authoritative. Draft creation is an initial state, not a status transition: history cannot represent null or equal old/new statuses. The first history entry is the actual Draft -> Submitted transition.
Facility assessments are associated with SchoolID, not RequirementID. No unsupported joins/columns were added.

## Provisional policy requiring Harsh and Friend 1 approval
- Active School Representative in an approved school with active SchoolMembers membership can read; only active primary member can write. Access is rechecked in SQL for every operation with user/role active checks.
- Draft is editable; Submitted and all later states are read-only in this module. Primary representative can manage the school's draft, including a prior primary member's draft. Confirm whether the original submitter must additionally be required.
- Evidence may be uploaded to Draft only; school members may download authorized records. Verifier evidence access and downstream status changes are Friend 3's separately agreed handoff.
- Upload cap 2 MiB fits default request limits in principle, but deployment limits must be confirmed. Signature checks are not malware scanning. Do not expose App_Data directly; grant application identity only required folder permissions. For deployment, provide malware scanning/quotas and orphan-file reconciliation, secure storage and backups. If a SQL commit result is uncertain, preserve file and reconcile rather than delete possibly committed evidence.
- Existing login must actually create session with SessionHelper.SetUserSession. Baseline Login.aspx.cs verifies passwords but does not set session. Harsh owns fixing it. Base class also requires session-bound ViewState and individual guarded handlers. Review shared session rotation/CSRF policy before release.
- Notify/audit integration shared services remain pending Harsh's agreed API.

## Install (friend's Visual Studio; only after lead approves project registration)
1. Confirm branch: git checkout feature/requirements; git pull --ff-only origin feature/requirements
2. Copy Models, DAL, BLL and Pages/Requirements from this package into project root. Do not overwrite another module.
3. Add files to classic .NET Framework 4.8 project using Show All Files -> Include In Project, or review the explicit entries in PROPOSED_REQUIREMENTS_CSPROJ_ENTRIES.txt. Harsh approves the resulting .csproj diff; this package does NOT change the shared project file.
4. Ensure NirmaanXConnection points to the local database with existing 21 scripts and default categories executed. Do not commit machine-specific Web.config or credentials.
5. Ensure authentication and approved synthetic school with active primary School Representative are available.
6. Rebuild in Windows Visual Studio. Open /Pages/Requirements/MyRequirements.aspx and /Pages/Requirements/FacilityAssessment.aspx after login. Navigation links between these pages are local; shared Site.Master navigation not edited.
7. Run local acceptance checks before PR: anonymous and wrong-role deny; cross-school access deny; inactive member deny; pending school deny; primary approved-school assessment saves and lists; invalid condition and overlong values reject; draft create/edit persists; inactive category rejects; stale RowVersion edit/submit rejects; successful submit changes status/timestamp and exactly one history entry; repeat submit rejects; approved non-primary can read but not write under provisional policy; safe evidence upload/download works; oversized, wrong signature, unauthorized evidence ID reject; submitted evidence upload rejects.
8. Inspect git diff: only module-owned files, approved project-file registration and agreed handoff documentation. Commit small feature increment, push to feature/requirements and open PR for Harsh. Never directly merge master.

## No runtime success claimed
Files created: Models/InfrastructureModels.cs, DAL/InfrastructureRequirementsDAL.cs, BLL/InfrastructureRequirementsBLL.cs, Pages/Requirements/RequirementModulePage.cs, FacilityAssessment.aspx/.cs/.designer.cs, MyRequirements.aspx/.cs/.designer.cs, RequirementDetails.aspx/.cs/.designer.cs, this handoff and proposed project entries. Existing files modified: none. Database DDL changes: none. Build/test: deferred to Windows team member as requested. Remote commit/PR: see Git history; do not treat this source-only commit as integration approval.
