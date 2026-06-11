# Project Rules for Codex

## Architecture Rule (Mandatory)

For this project, all new features and refactors must follow an **MVC structure**.

- `Model`: data classes, entities, repositories, and business data logic.
- `View`: Flutter UI widgets/screens only.
- `Controller`: state orchestration, user actions, and flow coordination between View and Model.

## Enforcement

- Do not place business/data logic directly inside Views.
- Do not mix UI rendering code into Models.
- Keep controllers as the bridge between View and Model.
- If existing code is not MVC, migrate touched areas toward MVC when making changes.

## Suggested Folder Structure

Use this structure for new app code under `lib/`:

- `lib/models/`
- `lib/views/`
- `lib/controllers/`

When needed, you may add:

- `lib/services/` (API/external integrations used by models/controllers)
- `lib/core/` (shared utilities, constants, theme, routing)

This MVC rule has priority for all implementation decisions in this repository.
