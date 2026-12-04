# Supabase setup notes for ScopeDesk

> This is a development setup guide. The schema is committed but has not yet been applied to a Supabase project. The current public ScopeDesk page is still a local-browser prototype; it does not authenticate or read/write Supabase data yet.

## 1. Create a development project

1. Sign in to Supabase and create a new project for ScopeDesk.
2. Use a development project first. Do not connect production client records during initial testing.
3. Keep the database password in a password manager.

## 2. Apply the database foundation

1. Open the Supabase project dashboard.
2. Open **SQL Editor** and create a new query.
3. Copy the full contents of `schema.sql` into the editor.
4. Review the script and run it.
5. Confirm that the tables appear in the `public` schema and that Row Level Security is enabled on all user-facing tables.

The initial schema creates profiles, workspaces, workspace memberships, clients, projects, requirements, requirement versions, change requests, approvals, meeting notes and project activity.

## 3. Authentication is the next implementation step

The current HTML prototype has no login screen or Supabase client. Do not paste credentials into `index.html` and do not consider the backend connected just because the SQL tables exist.

The next code release must add:
- Supabase Auth sign-up and sign-in.
- A workspace bootstrap flow. The database trigger adds the creator as the workspace owner when a workspace is created.
- Workspace-scoped queries using the authenticated user's session.
- Requirement version snapshots and approval records written to the database.
- Logout, session expiry and error states.

## 4. Keep credentials safe

- A Supabase publishable/anon key may be used in a browser only when the database has appropriate Row Level Security policies.
- Never place a Supabase `service_role` key or other secret in frontend JavaScript, GitHub Pages, source control or a public issue.
- Use server-side functions for privileged operations.
- Keep real client information out of the public demo until authentication and access controls have been implemented and tested.

## 5. Verify workspace isolation before using real data

After authentication and database integration are implemented, test with two separate user accounts:

1. Account A creates Workspace A and a test client.
2. Account B creates Workspace B and a different test client.
3. Confirm Account A cannot read, update or delete Workspace B's records.
4. Confirm Account B cannot read, update or delete Workspace A's records.
5. Test approvals and activity records as both an authorised and unauthorised user.

Do not move real client information into ScopeDesk until those tests pass.
