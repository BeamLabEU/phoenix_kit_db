# PR #8 follow-up

| # | Finding (VIBE_REVIEW.md) | Resolution |
|---|--------------------------|------------|
| 1 | Stale `/en/admin/db` router scope and `psql -lqt` preflight description in AGENTS.md, the `test_helper.exs` pin comment, and `live_case.ex` doc examples | Fixed: all now describe the unprefixed `/admin/db` scope and the `PostgresPreflight.check/1` DB check |
| 2 | Post-v0.4.0 changes (core floor 3.5.0, CSP nonce fix, security dep bumps) had no CHANGELOG entry | Fixed: `## Unreleased` section added to CHANGELOG.md |
| 3 | Four inline `style="…"` attributes in `show_live.html.heex` not nonce-covered | Recorded, not fixed: needs the scrollbar positioning moved into the `PhoenixKitDbTableScroller` hook; no browser in the review environment to verify. AGENTS.md already documents the gap |

Gate after the fixes: `mix precommit` clean (compile --warnings-as-errors,
deps.unlock --check-unused, hex.audit, format, credo --strict, dialyzer) and
`mix test` — 328 tests, 0 failures with PostgreSQL integration enabled.
