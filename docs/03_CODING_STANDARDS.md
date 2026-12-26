# NirmaanX Coding Standards

## Stack and compatibility
- Target .NET Framework 4.8 and classic ASP.NET Web Forms.
- Use C# language features supported by the project's configured CodeDom compiler. Avoid modern syntax unless verified in the project build.
- Use System.Data.SqlClient / ADO.NET. No ORM/framework migration without approval.

## Layering
- `Pages/**/*.aspx`: markup and UI controls.
- `Pages/**/*.aspx.cs`: Web Forms event handlers and page orchestration only.
- `Models/`: simple typed models/DTOs.
- `BLL/`: business rules, validation and workflow orchestration.
- `DAL/`: SQL and persistence only.
- `Helpers/`: cross-cutting utilities approved by lead.
- Do not place SQL in page code-behind.

## C# conventions
- Namespace prefix `NirmaanX.Web`.
- PascalCase for classes, methods and public properties; camelCase for local variables/parameters.
- Keep methods focused and avoid duplicated validation/business rules.
- Use `using` for `SqlConnection`, `SqlCommand`, readers and streams.
- Handle exceptions at appropriate boundaries; log safe diagnostic details, never return stack traces or secrets to users.
- Avoid logging passwords, password hashes, tokens, connection strings or sensitive personal data.

## SQL / DAL
- Always use parameters (`SqlParameter` / `Parameters.Add`). Never concatenate user input into SQL.
- Use explicit SQL types and lengths where appropriate.
- Use transactions for multi-step operations and status+history writes.
- Use UTC timestamps consistent with schema defaults.
- Check affected row counts and handle missing/duplicate records.
- Respect FK, CHECK, UNIQUE and ROWVERSION constraints in the DDL.

## Web Forms security
- Enforce authorization server-side on every protected page and every state-changing handler.
- Do not rely on hiding menu links or client-side checks.
- Validate all posted values server-side; encode output appropriately.
- Use anti-CSRF protection for state-changing forms where applicable.
- Configure session/cookies securely for deployment (Secure, HttpOnly, appropriate SameSite; HTTPS).
- Regenerate/rotate session identifier at authentication boundary using an approved safe approach; test it.
- Logout must clear/abandon session and prevent cached protected content from being reused.
- Restrict uploads by extension, MIME/signature, size and generated storage name; store outside executable web paths where feasible.

## UI
- Use existing navy `#0D2942`, saffron `#DF9000`, cream `#FCFBF9` palette.
- Responsive, keyboard-accessible labels, validation feedback and focus states.
- Reuse existing Bootstrap version/assets and established CSS naming patterns.
- Do not introduce new UI frameworks or redesign shared header/homepage without lead approval.

## Project file
This is a classic Web Application `.csproj`. New C# files may need explicit `<Compile Include="..." />`; new `.aspx` pages need correct Content and code-behind/designer entries. Use Visual Studio Add New Item and inspect the `.csproj` diff. Do not hand-edit project entries casually.

## Quality gate
Build solution; test expected and invalid input; test role denial and unauthenticated access; test database constraints; inspect responsive layout; check Git diff for unrelated changes; update docs; open PR.
