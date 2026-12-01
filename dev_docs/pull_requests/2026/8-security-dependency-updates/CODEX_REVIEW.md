# PR #8 dependency security updates

Reviewed PR head `f56498e` against `main` at `b631acb` on 2026-12-01.

All four Hex lock entries in the PR match the entries already on main, including
their dependency requirements and checksums. They pin db_connection 2.10.3,
mdex 0.15.0, mdex_native 0.3.5 and lazy_html 0.1.16. The plugin and its
tests contain no uses of the removed MDEx sigil.

The merge conflicted on the adjacent leaf entry. Keeping main's leaf 0.13.7
preserves the dependency upgrades already integrated there. The resolved
lockfile matches main byte for byte.

All 328 tests passed with PostgreSQL integration enabled. The precommit
checks passed, including the Hex audit, formatting, Credo and Dialyzer.
