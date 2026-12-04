# ScopeDesk

ScopeDesk is a client requirements and project-memory workspace. It is being developed in releases, with the first release focused on client records, project records, requirements, change requests, meeting notes and a chronological project history.

## Live prototype

https://sagnik65.github.io/sagnik-portfolio/scope-desk/

## Release 0.1 — what works

- Create and search client records.
- Create projects connected to clients.
- Record structured requirements with priority, category and status.
- Edit a requirement while automatically incrementing its version and recording the old and new wording in the timeline.
- Submit change requests separately from the current scope.
- Review and approve or reject change requests; optionally apply revised wording to the linked requirement.
- Record meeting notes against a project.
- View recent activity and project-level history.
- Export and import a JSON workspace backup.
- Responsive desktop and mobile layouts.

## Data and security status

This first release is a **browser-local prototype**. Workspace data is stored in the current browser using `localStorage`. It is not a shared cloud application, it has no user login, and it is not suitable for storing confidential client information or production records. Do not enter real customer data into this public demo.

The repository includes a Supabase SQL foundation in `supabase/schema.sql`. It defines workspace membership, clients, projects, requirements, version history, change requests, approvals, meeting notes and an append-only activity table with Row Level Security policies. It has **not** been applied to a Supabase project and no cloud credentials are configured.

## Next release

1. Provision a Supabase project and configure Auth.
2. Apply and test the schema in `supabase/schema.sql`.
3. Replace local-only persistence with authenticated Supabase queries.
4. Add workspace invitations and role-based permissions.
5. Add protected document uploads.
6. Add AI-assisted requirement extraction only after source records are stored securely.

## Run locally

Open `index.html` in a modern browser or serve this folder using a local static server. The prototype has no build step.

## Important

The sample clients and projects are fictional demo records. The application is not connected to email, WhatsApp, GoHighLevel or any other client communication channel.
