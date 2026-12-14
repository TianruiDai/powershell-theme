# Coding Standards

Review rules for PowerShell work in this repo. Deterministic gates (UTF-8 BOM,
`prototype/` off main) live in `tools/pre-commit.ps1`; the rules below are
judgement calls the reviewer agent enforces. Run `tools/check.ps1` for the
mechanical chain (BOM restore, syntax check, both Pester suites).

## PowerShell operator precedence

- `-join` and `-f` bind tighter than `+` and than command arguments. Parenthesize
  the left operand: `(Get-X -Param v) -join "`n"`, never
  `Get-X -Param v -join "`n"`; `("a" + "b") -f $x`, never `"a" + "b" -f $x`.
- Wrap the whole pipeline in `@()`: `@($tree.Keys | Where-Object {...})`, never
  `@($tree.Keys) | Where-Object {...}` — a single result then behaves like a
  scalar string and `$arr[0]` returns the first character.

## Automatic variables

- Parameter names must not collide with automatic variables: no `-Home`, `-Host`,
  `-PID`, `-Path` is fine. `$HOME`, `$HOST`, `$PID`, `$PWD`, `$PSVersionTable`
  are read-only.

## Test isolation

- Tests must not mutate shared fixtures (`$TestTree`-style trees): a test that
  needs to modify data builds a private tree instead.
- Tests that depend on global module state (`$script:CliTree`,
  `$script:CliSubtrees`) load it explicitly (`$null = Import-CliIndex`), never
  rely on a previous test having loaded it.

## Interactive loops and automated e2e

- `Read-Host` loops block forever on piped stdin. Automated e2e runs only
  non-interactive paths (`/showcli <cmd>` detail pages); interactive loops are
  covered by Pester mocks (`Mock Read-Host`) and verified on a real terminal.

## Documents

- README/GLOSSARY must not hard-code numbers the environment can state itself
  (test counts, entry counts): say "run `tools/check.ps1`" instead, or point at
  the data file.
