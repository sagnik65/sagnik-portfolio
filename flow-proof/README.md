# FlowProof

FlowProof is a browser-based workflow QA workbench for inspecting automation paths before launch.

## What works in this version
- Edit workflow step names and descriptions.
- Add and remove email, SMS, wait, condition and action steps.
- Starter patterns for lead follow-up, appointment reminders and blank workflows.
- Validate references, entry triggers and unreachable steps.
- Simulate reply/no-reply/booked scenarios across condition branches.
- Run a test suite and export a JSON report.
- Save the workflow and recent test result in browser local storage.

## Important limitations
This GitHub Pages version is a client-side workflow simulator. It does not connect to GoHighLevel or any CRM, send real email/SMS, or synchronize workflows between users/devices. Each browser has its own local workspace. A production shared version needs an authenticated backend, account/workspace storage, connector credentials and provider-side test adapters.

## Use
Open the live site, edit the sample workflow, test each scenario, and export the JSON report.

Live app: https://sagnik65.github.io/sagnik-portfolio/flow-proof/
