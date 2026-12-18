# APS GDS - Annual Events & Tutorial Repositories (Index)

This repository is the **index and governance home** for tutorials and
workshops organized by the **APS Group on Data Science (GDS)** for annual
meetings (e.g., the APS Global Physics Summit). It contains no code itself:
it links every event's repository and documents the conventions used to build
new event repositories, so future organizers can clone the pattern rather
than rediscover it.

**Maintainers:** APS-GDS organization owners.
**For students:** you almost certainly want one of the linked event
repositories below, not this page.

## Current and past events

| Year | Event | GDS session / tutorial | Event repository | Status |
|------|-------|------------------------|------------------|--------|
| 2027 | APS Global Physics Summit, Atlanta, GA (Apr 10-14, 2027) | Short course: *Data Science and AI for Physics: From Physics Principles to Scientific Applications* (TCIU/Spacekime; organizer: Ivo D. Dinov, SOCR) | [GPS-2027-Spacekime-Analytics](../GPS-2027-Spacekime-Analytics) | In preparation |
| 2027 | APS Global Physics Summit | Tutorial: *Data Science and AI for Physics: Generative Models and Agentic Workflows* | TBD | Planned |
| 2027 | APS Global Physics Summit | Tutorial: *Integrating Data Science and AI into the Undergraduate Physics Curriculum* | TBD | Planned |

(After each event: set **Status** to *Archived* and archive the event
repository, or keep it active if students should still launch Codespaces from
it - archived repositories are read-only.)

## Repository naming convention

`<MEETING>-<YEAR>-<TOPIC-SLUG>`

Examples: `GPS-2027-Spacekime-Analytics`, `GPS-2028-Generative-Models`.

## Why one repository per tutorial (not everything in one repo)

1. **Codespace startup time** is proportional to repository and environment
   size; a small, focused repository starts fastest for students.
2. **Environment isolation**: each tutorial installs only the packages it
   needs (R, Python, or otherwise) via its own `.devcontainer/`.
3. **Discoverability**: one short link per event; students never hunt through
   folders to find "their" notebook.
4. **Longevity**: each event repository is a frozen, citable record of that
   year's materials, while this index provides continuity.
5. **Governance**: permissions, issues, and discussions stay per-event.

Note: GitHub *Projects* (kanban boards) are optional planning tools. What
students interact with are *repositories* - that is what this index tracks.

## How to provision a new event tutorial repository (checklist)

1. **Create the repository** under the `APS-GDS` organization, named per the
   convention above, visibility **Public** (so attendees need no org
   membership; their personal GitHub free allowances cover a half-day
   session).
2. **Copy the tutorial kit** from the most recent event repository:
   `.devcontainer/devcontainer.json`, `setup/`, `notebooks/`, `.gitignore`,
   and the event `ReadMe.md`.
3. **Customize**: drop your notebooks into `notebooks/`, add their R package
   dependencies to `setup/install-packages.R`, adjust the devcontainer
   feature list if your stack differs (e.g., Quarto, Python-only).
4. **Build, provision, test** by following Part A of the event ReadMe
   (create codespace, smoke test, knit every notebook, enable prebuilds,
   warm data caches).
5. **Announce**: add a row to the table above and link the repository from
   the APS GDS program page (engage.aps.org) and, for SOCR events, the SOCR
   news page (wiki.socr.umich.edu).
6. **Optionally mark the event repository as a Template repository**
   (Settings -> "Template repository") so next year's organizers can use
   "Use this template" instead of copying files by hand.

## Roles and permissions

| Role | Who | What they can do |
|------|-----|------------------|
| Org owner | GDS leadership | Create repositories, org settings, billing, Copilot seats |
| Repository admin | Event organizers (instructors) | Push, manage settings/prebuilds, respond to issues |
| Students / attendees | Anyone (public repo) | Read + launch their own Codespace; no push access needed |

## Event lifecycle

`Preparation` (repo created, kit customized) ->
`Testing` (Part A checklist green, prebuild ready) ->
`Active` (session day) ->
`Archived` (materials frozen; index row updated).
