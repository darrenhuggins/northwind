# Northwind Claims

A deliberately busy demo app, with a different industry application for each prospect, used to show how Novus builds its overview on first scan.
Front end only, mock data, no backend. Published on GitHub Pages: https://darrenhuggins.github.io/northwind/

## Industries

The first screen is an industry picker. Choosing one opens a full app for that vertical, then a persona sign-in.
Insurance (Northwind Claims), Banking, Healthcare, Retail, Telecom, Manufacturing, Travel & Hospitality, Public Sector and HR & Workforce.
Each non-insurance vertical is defined as data in `src/verticals/defs.ts` (entities, fields, dashboard, wizard, rules, integrations, agents) and rendered by shared pages in `src/pages/generic.tsx`: about 16 pages and 2 AI agents each. To add a vertical, add one entry to `VERTICALS`.
Deep link straight to one with `#/?v=banking`.

## Northwind Claims (insurance)

- About 26 routes (HashRouter): dashboard, claims list and detail, a four-step loss report, assignments, reserves, fraud, subrogation, payments, batch payments, policies, customers, adjusters, vendors, documents, reports, report builder, audit log, notifications, settings (profile, roles, rules, integrations) and help.
- Stable `data-testid` attributes on key controls, so tagging and guides have reliable targets.
- Sign in as any of five personas (adjuster, manager, SIU analyst, finance, administrator). The choice is kept in `localStorage`.

## Demo cycle: discover, then reset

`main` ships with **no** Novus or Pendo code, and the demo never installs any. Novus works out the overview from the repo alone.

1. Add the repo in Novus and walk through the overview it builds after the first scan. Novus opens its own "Install Novus" PRs; do not merge them.
2. Deactivate the app in Novus settings (manual; there is no API for it).
3. Run `scripts/reset-demo.sh`. It closes any open Novus PRs without merging, deletes the `novus/*` branches, and checks that `main` still has no analytics code (it exits non-zero if it does). Use `--dry-run` to see what it would do first.

Everything on the GitHub side is plain Git, so the cycle can be repeated as often as needed.

If you ever want an instrumented variant, `scripts/rollback.sh <merge-sha>` opens a revert PR for a merged instrumentation PR.

## Develop

```bash
npm install
npm run dev
npm run build
```
