# Uploaded ZIP Snapshot Manifest

- Archive: `NirmaanX-master.zip`
- Root folder: `NirmaanX-master/`
- Archive root commit identifier: `c4c7ce1e2db607678aa1920721bc7ef0c0b147c7`
- Project file: `NirmaanX.Web.csproj`
- Target framework: .NET Framework 4.8
- Database scripts: 01_CreateDatabase.sql plus 21 table scripts
- Source folders: `BLL`, `DAL`, `Helpers`, `Models`, `Pages/Account`, `App_Start`
- Shared UI: `Site.Master`, `Default.aspx`, CSS and Bootstrap assets

## Observed discrepancy to resolve
The user reported creating `ProtectedPage.cs` after the ZIP was exported. It is not present in this ZIP and is not listed in the `.csproj` compile items. Check current repository/working copy before creating or including it.

## Configuration caution
The ZIP's Web.config includes a developer-specific SQL Server instance in its connection string. This value has intentionally not been copied into this pack. Replace hardcoded machine-specific configuration with a safe local configuration process and ensure secrets/config overrides are not committed.
