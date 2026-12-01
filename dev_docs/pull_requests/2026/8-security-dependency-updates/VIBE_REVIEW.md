# PR #8 review: security dependency updates + the post-v0.4.0 changes

Reviewer: Mistral Vibe. Scope: PR #8 head `f56498e` (merged as `ada1235`), plus
every commit on `main` since the `v0.4.0` tag — `git diff v0.4.0..HEAD`:
`ef85449` (core floor 3.5.0), `e342c75` / `18ac2b2` / `b331047` / `b631acb` (lock
upgrades), `b3fa725` (CSP nonce fix + lint test), `425686e` + `f56498e` (PR #8).
PR #7 was already reviewed (`../7-quality-sweep/`); this file is the first
review of #8 by this agent (only `CODEX_REVIEW.md` existed).

Baseline on `main` at `ada1235`: **328 tests, 0 failures** with PostgreSQL
integration enabled (DB `phoenix_kit_db_test` reachable), and `mix precommit`
green: `compile --warnings-as-errors`, `deps.unlock --check-unused`,
`mix hex.audit` ("No retired or security advisory packages found"),
`format --check-formatted`, `credo --strict` (no issues), dialyzer (only the
2 known Gettext false positives in `.dialyzer_ignore.exs`).

## Findings

No BUG-level findings. The recent changes are lock-only bumps plus two small,
well-tested code changes; the suite and the full gate pass on them as merged.

### NITPICK (fixed in this review)

**1. Doc drift left by `1f2b28b` / `ef85449`.** The test-router scope moved
from `/en/admin/db` to `/admin/db` and the DB preflight moved from `psql -lqt`
to `PhoenixKit.TestSupport.PostgresPreflight.check/1`, but three places still
described the old behaviour: AGENTS.md's Testing section (`psql -lqt` listing,
router scope `/en/admin/db`), the comment above the `:persistent_term` pin in
`test/test_helper.exs` (self-contradictory: "admin paths always get the
default `en` locale … so our router scope is `/admin/db`"), and three doc
examples in `test/support/live_case.ex` using `live(conn, "/en/admin/db")`.
All updated to match the current helper and router.

**2. No CHANGELOG entry for the post-v0.4.0 changes.** `v0.4.0` is tagged, so
the floor raise to `>= 3.5.0` (consumer-visible: it changes the published
requirement), the CSP nonce fix and the security bumps were unreleased and
undocumented; the 0.4.0 entry's "the floor is unchanged" was only true at tag
time. Added an `## Unreleased` section recording all three (the same
collect-under-Unreleased flow `599c18f` used before the 0.4.0 release commit).

### NITPICK (recorded, not fixed)

**3. Inline `style="…"` attributes are still not nonce-covered.** The fake
scrollbar in `show_live.html.heex` sets four of them (lines ~186, ~192, ~198,
~209: `--total-pages`, marker zones/tops, the scrollbar content height), and a
strict `style-src 'self' 'nonce-…'` policy blocks attributes no nonce can cover.
AGENTS.md already records this gap ("not covered yet"). The real fix is moving
the dynamic positioning into the `PhoenixKitDbTableScroller` hook (CSSOM writes
are not CSP-blocked) and expressing the rest as rules in the nonce'd `<style>`
block; not done here because this environment has no browser to verify the
scrollbar still snaps to pages after a patch, and a wrong guess would regress
the one piece of JS-driven UI the module has. The lint test deliberately does
not scan for `style=` attributes yet, so the suite stays green.

## Verified as correct

- **PR #8 is lock-only and coherent.** `db_connection 2.10.3` (EEF-CVE-2026-133555),
  `mdex 0.15.0`, `mdex_native 0.3.5`, `lazy_html 0.1.16`; the merge resolution
  matches `main`'s tree byte for byte (clean working tree, `--check-unused`
  passes, hex.audit clean), and nothing in `lib/`/`test/` uses an mdex sigil.
- **The wider lock upgrades resolve against the pins**: postgrex 0.23.0
  satisfies `~> 0.17`, phoenix_live_view 1.2.15 satisfies `~> 1.1` and core's
  own requirement, phoenix_kit 3.10.0 satisfies the new `>= 3.5.0 and < 4.0.0`
  pin — and 328 tests pass on exactly this set, integration included.
- **The core pin is guarded end to end**: `mix.exs`, AGENTS.md and
  `test/core_pin_conformance_test.exs` all say `>= 3.5.0 and < 4.0.0`;
  `@must_admit`/`@must_reject` cover 3.5.x–3.9.x vs 3.4.x/4.0.0, and the test
  still fails on a committed `path:` dep via the committed-literal fallback.
- **The CSP fix matches core's real API.** Locked core 3.10.0 ships
  `PhoenixKitWeb.CSP` with `nonce/1` and `on_mount/4` reading session key
  `"phoenix_kit_csp_nonces"` — exactly what `csp_inline_tags_test.exs` drives;
  `PhoenixKitDb.Web.CSP.nonce/1` feature-detects through `apply/3`, so a core
  below the nonce feature still compiles and answers `nil` (no attribute
  rendered), as AGENTS.md requires. The lint test (9 tests) scans all of `lib/`
  plus the one shipped JS bundle and passes: the only inline tag is the nonce'd
  `<style>`, no inline event handlers, no unstamped `createElement("style")`.
- **`ef85449`'s direct preflight call is safe at the new floor's locked core**:
  `PhoenixKit.TestSupport.PostgresPreflight.check/1` exists in 3.10.0 and the
  helper found the DB on this machine (integration ran, not excluded).
  Caveat: only 3.10.0 is fetched here; whether 3.5.0 itself ships the
  preflight module could not be checked offline — it is test-only code, so the
  blast radius is a loud helper error, not a runtime one.

## Gate after this review

`mix precommit` and `mix test` (328 tests) re-run after the doc/CHANGELOG
edits below — see `FOLLOW_UP.md`.
