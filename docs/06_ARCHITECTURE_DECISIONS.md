# NirmaanX Architecture Decisions Register

| ID | Decision / current rule | Status |
|---|---|---|
| ADR-001 | Retain ASP.NET Web Forms on .NET Framework 4.8; no framework migration. | Confirmed by project file |
| ADR-002 | Use layered Web Forms + BLL + DAL + Models architecture with ADO.NET. | Existing source pattern |
| ADR-003 | Use SQL Server schema represented by 21 scripts in `Database/`. | Existing scripts; live DB must be checked |
| ADR-004 | Keep NirmaanX navy/saffron/cream government-portal design system. | User-approved project direction |
| ADR-005 | Four developers work on separate feature branches; PR review before merge. | Team workflow proposal; confirm default branch |
| ADR-006 | Harsh controls shared authentication, master layout, config, project file and schema changes. | Proposed team ownership |
| ADR-007 | Requirements lifecycle must have one agreed owner for status transitions and history writes. | Must finalize interface before parallel coding |
| ADR-008 | Machine-specific connection string must not be shared/committed. | Required security action |

## Change process
For each new decision, add: context, options considered, selected approach, impact, affected files/tables, migration/rollback plan, owner, date and approval. Do not silently change existing architecture.
