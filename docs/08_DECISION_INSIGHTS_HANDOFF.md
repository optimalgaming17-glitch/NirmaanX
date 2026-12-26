# NirmaanX: Decision Insights handoff
## Scope
Read-only, role-scoped dashboard using existing SQL Server tables. No migration, DDL, new credentials, payment gateway or external API. Retains .NET Framework 4.8 Web Forms and ADO.NET. Charts use native HTML/CSS/SVG so they work without a chart CDN. This implementation adapts the seminar's decision-support concept, not its Python/Flask/MySQL example stack.

## Entry points
My Workspace > Decision Insights, and Workflow Dashboard > Infrastructure intelligence.

## Roles and data
The page derives its role from the session (Administrator, Verifier, School Representative, Authority Representative, Supporter in that order when several are present). Active user and exact active database role are checked again on each query. Approved schools only; school representatives see active memberships, authority representatives see non-cancelled own assignments, verifiers see review/priority states and administrators/supporters see their existing downstream eligible states. Supporters only see their own commitment totals. Authority progress uses activities assigned to that user. Only admin/authority see delivery and impact counts; admin/verifier see latest assessed priority scores. No other user's credentials, evidence paths or personal contacts are queried.
Estimated and reached beneficiary counts are sums, not distinct people. Missing reports remain "Not reported." Critical flags use actual assessed critical (where permitted), reported critical severity or immediate urgency; the attention list also includes overdue activities. It does not automatically act or change priority. The dashboard provides current state, category, district, month, school workload and severity charts, filters, aggregate CSV and print.

## Files
Pages/Workspace/DecisionInsights.aspx, .aspx.cs, .aspx.designer.cs; Models/DecisionInsightRow.cs; DAL/DecisionInsightsDAL.cs; BLL/DecisionInsightsBLL.cs; existing dashboard markup and master menu links; project registration.

## Test checklist
1. Rebuild classic Web Forms project on Windows using its local SQL connection. Log into each of five roles and open Decision Insights from workflow dashboard and My Workspace.
2. Verify totals against known test requirement status, priority, support and activity records. Zero records must show zero counts and empty messages, not demo numbers.
3. Verify each role sees only permitted record scope, no unauthorized raw detail, and a guest is redirected to login. Deactivate a role/account and verify the database guard returns no analytic data.
4. Try category/district/period filters, CSV export and print. Verify non-ASCII school labels and HTML/formula escaping.
5. Check existing modules, local database rows, configuration and original master remain unchanged. No database scripts need executing.
6. Windows compile/runtime and full acceptance testing are pending until verified by developer.
