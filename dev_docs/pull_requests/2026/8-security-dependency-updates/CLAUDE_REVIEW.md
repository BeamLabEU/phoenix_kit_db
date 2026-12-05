# Review: PR #8 and every change since v0.4.0

Range `v0.4.0..82fbf2c` (PR #8 plus the direct commits on `main`): core floor
raised to 3.5.0, CSP nonce on the Show page's inline `<style>`
(`PhoenixKitDb.Web.CSP`, `test/csp_inline_tags_test.exs`), the unconditional
`PostgresPreflight` check in `test/test_helper.exs`, doc fixes, lock refreshes.
Reviewed 2026-12-05 against core 3.10.0 (the locked version).

## Verified, no change needed

- **Feature detection is still needed.** `PhoenixKitWeb.CSP` arrived in core
  3.10.0, above the 3.5.0 floor, so `PhoenixKitDb.Web.CSP` must keep the
  `Code.ensure_loaded?/1` + `apply/3` route. A direct call would not compile on
  a 3.5–3.9 core.
- **The nonce reaches the connected render.** `use PhoenixKitWeb, :live_view`
  carries `on_mount PhoenixKitWeb.CSP` in core, which restores the nonce from
  the live session into the LiveView process, so `nonce/1` answers the same
  value on the dead and the connected render, and on live navigation into
  the Show page.
- **`PostgresPreflight` without a guard is safe.** It has shipped in core's
  `lib/` since 2.43.0, below the new floor.
- **The core pin test** admits 3.5.0–3.9.9 and rejects 3.4.x, 2.x and 4.0.0,
  matching `mix.exs`.
- `mix hex.outdated`: every direct dependency is current.

## Findings

### NITPICK — stale "published core has no `PhoenixKitWeb.CSP`" test comment

`test/csp_inline_tags_test.exs` said the published core lacks the module. Core
3.10.0 has it, and the "core has nonce support" test now takes its real
branch. **Fixed:** the comment names the version boundary (below 3.10.0).

### IMPROVEMENT - MEDIUM — the `style="…"` gap was recorded without its consequence

AGENTS.md said only that inline `style` attributes "are not covered yet", and
the earlier follow-up deferred them. Core's own CSP guide has the host's policy
carry `style-src-attr 'unsafe-inline'`, because core's own pages set style
attributes too. So the policy core documents already admits them. **Fixed (docs):**
AGENTS.md now explains why the lint skips them and what breaks under a policy
without `style-src-attr` (the fake scrollbar's track height and marker
placement; pagination still works). It also names the fix if that ever
matters: move the values into `PhoenixKitDbTableScroller`, whose CSSOM writes
are not checked. The code is not changed: it needs a browser to verify and has
no user asking for it.

### NITPICK — dead conditional in the page-marker offset

The marker `top` computation re-checked `@preview.total_pages > 1` inside a
block already guarded by the same condition. **Fixed:** removed. The division
stays safe under the outer guard.

### NITPICK — CHANGELOG named lock versions that have since moved, and implied consumers get them

The Unreleased entry listed `mdex 0.15.0` / `mdex_native 0.3.5`. The lock now
holds 0.15.1 / 0.3.6. `mix.lock` is not in the package's `files:`, so these
are this repo's development pins, not something a host inherits. **Fixed:** the
entry gives the current versions, says the lock does not ship, and says when
the CSP nonce actually applies (core 3.10.0 and later).

## Gate

`mix format`, `mix precommit` (compile --warnings-as-errors, deps.unlock
--check-unused, hex.audit, format --check-formatted, credo --strict, dialyzer)
clean. `mix test`: 328 tests, 0 failures, PostgreSQL integration enabled.

Environment note: the first `mix test` / `mix precommit` stopped on
"the dependency build is outdated" for `phoenix_kit` in both `test` and `dev`.
A `mix deps.compile phoenix_kit` per env cleared it. That is a local build
artefact, not a repo problem.
