# NirmaanX — Developer 3 + Developer 4 integration (fork only)

This branch combines the exact Developer 3 requirements branch (80ed47c778e4cefec1291a03d354f660c733e3f3) and Developer 4 verification/support branch (3baa7377f4bb46970acaf1557f0c5a5b474ed465). Both histories are preserved. The project file contains both sets of approved registrations.

- Requirements, facility assessments and submitted evidence use one shared NirmaanXDB database and RequirementID.
- Developer 3: Draft to Submitted. Developer 4: Submitted to UnderReview, Verified, Prioritized, Assigned, InProgress, Completed, Closed. Additional rejection, clarification and cancellation paths are in module handoffs.
- No database schema edits. No shared authentication, Web.config, Site.Master, or another team's module changes. Machine-specific local setup must remain local. Core authentication and shared menu integration are Harsh's separate work.
- Verification and support views use the common approved session helper and active database roles. Assignment and progress scope requires an explicitly assigned active authority representative.

## Local evidence / testing status
The developer reported a successful combined Windows rebuild and created synthetic local test roles. Screenshots confirmed an approved synthetic school, requirement #2 (Hostel) submitted through Developer 3, visible on the verification page with evidence, UnderReview, priority 80/Critical with Prioritized status, two support proposals saved, mapping activation audit entries and Assignment #1 to Test Authority with Assigned status. The user asked to stop further testing. Authority acceptance/start, full support fulfillment, progress/impact/closure, and negative security tests are **not verified**. Do not treat this as a release certification.

## Next team integration
Integrate the lead's secure login/session/role redirects and shared navigation, then Friend 1 school management, notification and shared audit contracts, clarification resubmission, and run the remaining acceptance tests when the team is ready. Original upstream master and draft PR #3 remain unchanged.


## Combined website navigation (lead-approved integration branch only)
School Services now links Submit Requirement, Track Requirement, and Facility Assessment. Support a School opens the support workflow. After authenticated session creation, My Workspace shows links for School Representative, Verifier, Administrator, Authority Representative, and Supporter, appropriate to their roles. Header Login becomes Switch account. Underlying pages continue to enforce role and record authorization. Only Site.Master, its code-behind, and designer changed; Login.aspx.cs and core authentication intentionally remain owned by the lead. To update the existing local working copy, replace exactly these three master files and rebuild, preserving local Web.config and working login session code. The new navigation is source-reviewed, not Windows-runtime tested.


## Workflow dashboard
An integration-specific protected Pages/Workspace/WorkflowDashboard.aspx links all implemented pages by signed-in role. Access from My Workspace → Workflow Dashboard. This is not a replacement for the core team's Admin Dashboard. Registered page + code-behind + designer additively. Keep the actual working login/session and local connection string. Source reviewed; runtime verification remains deferred.


## Automatic dashboard routing (lead approved)
Successful AuthBLL authentication now clears prior account session values, sets the existing SessionHelper user session, and redirects to the role-aware WorkflowDashboard. This is an integration-branch-only login change, consistent with the developer's existing local demo login. No credential checks removed, no passwords/hashes exposed, and no Web.config changes. Production-grade session ID rotation and secure logout remain lead-owned integration gates; preserve or reconcile the core team's later login improvements before merging upstream. No new runtime verification performed.
