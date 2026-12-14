# AGENTS.md

## Agent skills

### Issue tracker

Issues live in GitHub Issues (`TianruiDai/powershell-theme`), operated via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Domain docs

Single-context: one `GLOSSARY.md` at the repo root, plus `docs/adr/`. See `docs/agents/domain.md`.

## PowerShell gotchas

Every `.ps1` / `.psd1` must carry a UTF-8 BOM (PowerShell 5.1 reads BOM-less files as GBK and corrupts non-ASCII). After any file rewrite, run `tools/check.ps1` before committing; the pre-commit hook enforces BOM and keeps `prototype/` off `main`. Review rules live in `CODING_STANDARDS.md`.
