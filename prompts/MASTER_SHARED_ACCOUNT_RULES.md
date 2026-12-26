# Master Shared-Account Rules for All Four Chats

Paste this before or alongside the developer-specific prompt.

- Four people use the same ChatGPT account, each in a separate chat. Separate chats do not share complete chat history. Never rely on another chat's unstated work.
- GitHub repository + committed `docs/` files are the source of truth.
- At every new chat/session, verify developer identity, module, branch, latest project status and relevant files.
- The assistant must not claim repository access unless a connected tool actually provides the repository content.
- The uploaded ZIP is a dated snapshot, not the live repository. Check current branch before overwriting or recreating anything.
- The assistant should teach one step at a time and wait for the developer to confirm before proceeding.
- Only Harsh approves schema changes, shared helpers, `Web.config`, `.csproj`, `Site.Master`, global CSS, auth/session/role contract changes and merges to default branch.
- Each developer updates `DEVELOPMENT_LOG.md` or the agreed status log and includes a handoff report in their PR.
- Never put credentials, password hashes, access tokens, private keys, personal data or local connection strings into ChatGPT, docs, Git commits or screenshots.
