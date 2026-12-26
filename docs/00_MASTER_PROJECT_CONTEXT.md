# NirmaanX — Master Project Context

## Project purpose
NirmaanX is a school-infrastructure needs and support coordination platform intended to help government schools report facility requirements, have submissions reviewed and verified, coordinate assignments/support, and track implementation progress and impact.

## Technology confirmed from uploaded source
- ASP.NET Web Forms / ASP.NET Web Application project
- C#
- .NET Framework **4.8** (`NirmaanX.Web.csproj` target framework)
- SQL Server and ADO.NET (`System.Data.SqlClient`)
- Bootstrap 5 assets are present, along with HTML, CSS and JavaScript
- Visual Studio classic Web Application project (`ToolsVersion=12.0`, non-SDK `.csproj`)
- Root namespace and assembly: `NirmaanX.Web`

Do not migrate to ASP.NET Core, MVC, React, Angular, Entity Framework, or another stack unless the project lead explicitly approves a separate migration decision.

## Branding / UI direction
- Navy: `#0D2942`
- Saffron: `#DF9000`
- Cream/off-white: `#FCFBF9`
- Professional, accessible, responsive Indian public-service portal style
- Clear navigation, readable forms/tables, restrained visual effects
- No 3D effects or generic AI-style decorative graphics
- Keep the approved homepage and shared master layout consistent; shared UI changes require lead review.

## Roles defined in SQL seed script
1. Administrator
2. School Representative
3. Verifier
4. Supporter
5. Authority Representative

Role names are data values. Match the exact spelling/casing used by the database seeds and use server-side authorization, not UI hiding alone.

## Existing source structure (snapshot)
- `BLL/AuthBLL.cs`
- `DAL/DatabaseHelper.cs`, `DAL/UserDAL.cs`
- `Helpers/PasswordHelper.cs`, `Helpers/SessionHelper.cs`
- `Models/UserModel.cs`
- `Pages/Account/Login.aspx` and code-behind/designer
- `Site.Master` and code-behind/designer
- `Default.aspx` and code-behind/designer
- `Content/CSS/login.css`, `Content/CSS/nirmaanx.css`, Bootstrap CSS/JS
- `Assets/Images/Logo/` and `Assets/Images/Banners/`
- `Database/` contains 21 table-creation scripts plus database creation script

## Existing authentication facts from snapshot
- `AuthBLL.Authenticate(email, password, out message)` validates input, retrieves user/hash through `UserDAL`, verifies password through `PasswordHelper`, rejects inactive accounts, retrieves active assigned roles, and returns a `UserModel` on success.
- `UserModel` includes `UserID`, `FullName`, `Email`, `Phone`, `IsActive`, timestamps and `List<string> Roles`.
- `UserDAL` uses parameterized ADO.NET SQL for user lookup, role lookup and email existence.
- `SessionHelper` stores user ID, name, email and roles in ASP.NET Session; password/hash are not stored in session.
- In this ZIP snapshot, Login code-behind calls `Authenticate` but only displays a success message. Session creation, safe redirect, logout, role-specific routing and protected page integration are not completed in that snapshot.
- `ProtectedPage.cs` is absent from this ZIP snapshot. It may exist in the live working tree after the ZIP was made; verify GitHub/current files before creating or replacing it.

## Project conventions
- Namespaces follow `NirmaanX.Web.<Layer>`.
- Keep UI in `.aspx`, event handlers in `.aspx.cs`, data access in DAL, business rules in BLL, and data shapes in Models.
- Use ADO.NET with parameterized commands and `using` blocks.
- Avoid returning password hashes from general UI-facing models.
- Use server-side validation and authorization for every protected action.
- Use UTC timestamps consistently where the existing schema uses `SYSUTCDATETIME()`.

## Known caution
The uploaded `Web.config` contains a developer-machine SQL Server instance in its connection string. Treat this as local-only configuration. Never copy it into shared docs, screenshots, source commits or prompts. The repository should use a safe configuration strategy and `.gitignore` rules for machine-specific settings.

## Source-of-truth rule
The current checked-out repository and its SQL scripts outrank this snapshot documentation. If source differs, report the difference and update this document only after the project lead confirms the intended state.
