# NirmaanX Git Workflow

## Branch policy
Confirm whether the repository's default branch is `master` or `main`; retain the existing name. The team conversation currently refers to `master`.

Suggested feature branches:
- `feature/harsh-core-auth`
- `feature/school-management`
- `feature/infrastructure-requirements`
- `feature/verification-support`

## First-time setup
```bash
git clone https://github.com/ritesh33-dotcom/NirmaanX.git
cd NirmaanX
git status
git branch -a
```
Check the actual default branch, then create your assigned branch from the latest default branch:
```bash
git switch <default-branch>
git pull origin <default-branch>
git switch -c feature/<your-assigned-branch>
```

## Daily start
```bash
git status
git fetch origin
git switch <default-branch>
git pull origin <default-branch>
git switch feature/<your-assigned-branch>
git merge <default-branch>
```
If the team prefers rebase, agree once and document it; do not mix rebase/merge habits on shared branches. Avoid rebasing a branch others are using.

## Commit and push
```bash
git status
git add <only-your-module-files>
git commit -m "Add <clear feature description>"
git push -u origin feature/<your-assigned-branch>
```
Use small commits. Do not commit local DB credentials, `bin/`, `obj/`, `.vs/`, generated secrets, real admin hashes/passwords or user data.

## Pull request checklist
- [ ] Correct target branch (existing default branch).
- [ ] Scope limited to assigned module.
- [ ] Solution builds on developer machine.
- [ ] Relevant success/failure/authorization tests completed.
- [ ] SQL migration reviewed and approved if applicable.
- [ ] No secrets/local connection strings.
- [ ] No accidental `.csproj`, Web.config, master page or shared CSS edits.
- [ ] Documentation and handoff updated.
- [ ] Harsh reviewed and approved before merge.

## Conflict and shared-file policy
Do not have multiple developers editing `Site.Master`, `Web.config`, `.csproj`, shared helpers, global CSS or shared database scripts concurrently. Ask Harsh to coordinate those changes. Never force-push shared branches. Do not commit directly to default branch.
