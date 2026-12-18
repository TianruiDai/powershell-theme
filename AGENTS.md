# AGENTS.md

## Agent skills

### Issue tracker

Issues live in GitHub Issues (`TianruiDai/powershell-theme`), operated via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Domain docs

Single-context: one `GLOSSARY.md` at the repo root, plus `docs/adr/`. See `docs/agents/domain.md`.

### Feature specs

Feature decisions live in `.scratch/<feature>/spec.md` (e.g. `deepcode`, `particles`). Read the matching spec before changing a feature, and update it first when a requirement changes.

## PowerShell gotchas

Every `.ps1` / `.psd1` must carry a UTF-8 BOM (PowerShell 5.1 reads BOM-less files as GBK and corrupts non-ASCII). After any file rewrite, run `tools/check.ps1` before committing; the pre-commit hook enforces BOM, keeps `prototype/` off `main`, and scans staged files for key literals. Review rules live in `CODING_STANDARDS.md`.

When nesting a verification shell, write a temp `.ps1` and run `powershell -NoProfile -ExecutionPolicy Bypass -File <path>`; inline `-Command` quoting mangles `$` and here-strings.
