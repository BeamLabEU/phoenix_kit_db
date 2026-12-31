# Review: PR #9 — Use core components in place of hand-built ones

Author: mdon. Reviewed 2026-12-31 against the published core 3.15.0, before the
merge. The fixes are in the commit that adds this file, on top of the merge.

The PR swaps the index table, its pager and two empty states for core
components, both page parsers for `Pagination.parse_page/1`, and the Activity
timestamps for `Date.for_viewer/3`.

## Verified, no change needed

- **Events and params are unchanged.** `<.pagination_controls on_page>` sends
  `change_page` with `phx-value-page`, which the existing handler takes.
- **`parse_page/1` is looser than what it replaces** (`"2abc"` is page 2, not
  1). Harmless: `list_tables/1` and `table_preview/3` clamp to the last page.
- **Timestamps cost no query per entry.** `for_viewer/3` reads its settings
  through the cache, and the viewer's country is resolved once per process.
- **Only the module's own timestamp is shifted.** Row values still go through
  `Cells.format/2`, so data is never shown in the viewer's zone.
- **CSP.** The inline script that `table_default fit` adds carries core's nonce.
- **Catalogues.** Only `Prev` and `Next` went; core translates its own pager.

## Findings

### BUG - MEDIUM — the core floor admitted cores the module crashes on

`Date.for_viewer/3` is new in core 3.15.0, but the PR left the floor at 3.14.1.
On 3.14.1 the Activity page would raise `UndefinedFunctionError` on its first
entry. **Fixed:** the floor is 3.15.0 in `mix.exs`, the conformance test
(3.14.1 is now a must-reject) and AGENTS.md, and the lock holds 3.15.0.

### IMPROVEMENT - MEDIUM — a long table name was cut off with no sign of it

A `lead` body cell is `max-w-0 overflow-hidden`; core's docs ask for its text to
sit in a `truncate` element. The link did not, so on a narrow screen
`public.phoenix_kit_…` was clipped mid-letter. **Fixed:** the link is
`block truncate` with the full name in `title`.

### IMPROVEMENT - MEDIUM — the index pager had no way to the first or last page

Without `ends`, core's pager offers the current page and two on either side.
**Fixed:** `ends` is set, which also shrinks Prev/Next to arrows on a phone and
marks the current page with `aria-current`.

### IMPROVEMENT - MEDIUM — no tests for the new behaviour

**Fixed:** tests cover the pager's buttons (with a search kept), the single-page
case, junk and out-of-range `?page=`, the lead column and column priorities, and
an Activity timestamp in a viewer's own time zone.

### NITPICK — leftovers

A private `parse_page/1` in `ShowLive` only forwarded to core, and the index
table body was indented one level too deep. **Fixed.**

## Not changed

- **The Show page keeps its own pager and data grid**, for the reasons in the PR.
- **The two `committed_trigger_test.exs` failures the PR reports** do not
  reproduce here: both pass.
- Column dropping and truncation were checked by markup and by reading core's
  `TableFit` hook, not in a browser.

## Gate

Each step of `mix precommit` run on its own and clean (compile
--warnings-as-errors, deps.unlock --check-unused, hex.audit, format
--check-formatted, credo --strict, dialyzer). The unused check first failed on
`comeonin`, which `bcrypt_elixir` 4.0.0 no longer needs; its lock entry is gone.
`mix test`: 333 tests, 0 failures, PostgreSQL integration enabled.
