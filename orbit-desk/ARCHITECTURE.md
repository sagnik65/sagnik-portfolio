# OrbitDesk — Production architecture roadmap

## Control plane
A self-hosted gateway should own sessions, routing, policy checks, tool execution requests, audit events and channel adapters.

## Agent layer
Specialist agents should have narrow roles and explicit tool allowlists. Each run should record the user request, selected agent, plan, tool calls, outputs, approvals and failures.

## Tool boundary
External actions should be executed only by server-side adapters. Do not place provider secrets in browser code or localStorage. Keep filesystem, shell, browser and account tools disabled until the user explicitly configures each one.

## Channels
Messaging connectors (for example WhatsApp, Telegram, Discord or Slack) should authenticate through provider-supported flows and use pairing/allowlists for inbound users.

## Memory
The prototype uses browser localStorage. A production edition should add a local database, per-user namespaces, retention controls, export and delete operations.

## Model provider
Add a server-side provider adapter with environment-based secrets, request timeouts, usage limits and safe failure handling. Model requests must be clearly distinguished from tools that create external side effects.
