# PR #8 follow-up

| # | Finding (VIBE_REVIEW.md) | Resolution |
|---|--------------------------|------------|
| 1 | Stale `/en/admin/db` router scope and `psql -lqt` preflight description in AGENTS.md, the `test_helper.exs` pin comment, and `live_case.ex` doc examples | Fixed: all now describe the unprefixed `/admin/db` scope and the `PostgresPreflight.check/1` DB check |
| 2 | Post-v0.4.0 changes (core floor 3.5.0, CSP nonce fix, security dep bumps) had no CHANGELOG entry | Fixed: `## Unreleased` section added to CHANGELOG.md |
| 3 | Four inline `style="…"` attributes in `show_live.html.heex` not nonce-covered | Recorded, not fixed: needs the scrollbar positioning moved into the `PhoenixKitDbTableScroller` hook; no browser in the review environment to verify. AGENTS.md already documents the gap |

Gate after the fixes: `mix precommit` clean (compile --warnings-as-errors,
deps.unlock --check-unused, hex.audit, format, credo --strict, dialyzer) and
`mix test` — 328 tests, 0 failures with PostgreSQL integration enabled.

## CLAUDE_REVIEW.md (whole v0.4.0..HEAD range)

| # | Finding | Resolution |
|---|---------|------------|
| 1 | Stale "published core has no `PhoenixKitWeb.CSP`" test comment | Fixed: names the 3.10.0 boundary |
| 2 | `style="…"` gap recorded without its consequence (VIBE #3) | Fixed in AGENTS.md: core's guide policy carries `style-src-attr 'unsafe-inline'`. The doc now says what breaks without it and where the fix would go. Code unchanged |
| 3 | Dead `total_pages > 1` conditional in the page-marker offset | Fixed: removed |
| 4 | CHANGELOG lock versions out of date, implied they ship | Fixed |

Gate: `mix precommit` clean, `mix test` 328 tests, 0 failures.

Later, before the 0.5.0 release: the core floor was raised to 3.10.0 at the
maintainer's request. `PhoenixKitWeb.CSP` is then always present, so the
unreleased `PhoenixKitDb.Web.CSP` feature-detection wrapper was removed and the
template calls core directly. Its unit tests were replaced by two Show-page
LiveView tests: the `<style>` carries the session's style nonce, and has no
`nonce=` attribute without one.
