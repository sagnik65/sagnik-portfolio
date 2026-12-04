# QueueLess

QueueLess is a simple token queue manager for clinics, salons and service desks.

## What works in this version
- Staff dashboard with waiting, serving, completed and estimated-wait metrics.
- Customer check-in form that creates numbered tokens.
- Staff actions to call next, complete or skip a token.
- Waiting-room display mode showing the active token and next customers.
- Venue name, token prefix and average service-time settings.
- Browser-local persistence and same-browser tab refresh via the storage event.
- Print customer ticket.

## Important deployment limitation
This public GitHub Pages build stores queue data in the visitor's browser localStorage. Each device/browser has its own queue and does not share updates with other devices. A real public queue for multiple customer phones and staff devices needs a hosted database with real-time subscriptions, authenticated staff roles, a venue-specific join URL and QR code. Those cloud services are not configured in this repository, so this version is labelled a local demo rather than a live shared queue.

## Live app
https://sagnik65.github.io/sagnik-portfolio/queue-less/
