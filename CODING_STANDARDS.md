# Coding Standards

Review rules for PowerShell work in this repo. Deterministic gates (UTF-8 BOM,
`prototype/` off main, secret-literal scan) live in `tools/pre-commit.ps1`; the
rules below are judgement calls the reviewer agent enforces. Run
`tools/check.ps1` for the mechanical chain (BOM restore, syntax check, secret
scan, Pester suites, SVG check).

## PowerShell operator precedence

- `-join` and `-f` bind tighter than `+` and than command arguments. Parenthesize
  the left operand: `(Get-X -Param v) -join "`n"`, never
  `Get-X -Param v -join "`n"`; `("a" + "b") -f $x`, never `"a" + "b" -f $x`.
- Wrap the whole pipeline in `@()`: `@($tree.Keys | Where-Object {...})`, never
  `@($tree.Keys) | Where-Object {...}` — a single result then behaves like a
  scalar string and `$arr[0]` returns the first character.
- In `-replace` substitution strings, reference capture groups as `${1}`, never
  `$1` — `'$1' + '0.5'` concatenates to `$10.5`, which PowerShell parses as
  group 10 and silently eats the reference.
- Passing many arguments to an external program: splat an array
  (`& $exe @args`), never interpolate one string (`& $exe "$($args)"`) — the
  program receives one literal argument.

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
- Windows Terminal settings samples come from `New-TestWtSettings` in
  `tests/test-helpers.ps1`, never hand-written JSON literals — the real nesting
  (`profiles.defaults`) must come from one place.
- Tests that replace global hooks must snapshot and restore them in `finally`
  (`$before = @($script:DsuThemeHooks); ...; finally { $script:DsuThemeHooks = $before }`).

## Interactive loops and automated e2e

- `Read-Host` loops block forever on piped stdin. Automated e2e runs only
  non-interactive paths (`/showcli <cmd>` detail pages); interactive loops are
  covered by Pester mocks (`Mock Read-Host`) and verified on a real terminal.

## Documents

- README/GLOSSARY must not hard-code numbers the environment can state itself
  (test counts, entry counts): say "run `tools/check.ps1`" instead, or point at
  the data file.
- A "single source of truth" claim must be grep-verifiable: before writing it,
  confirm the named table actually exists in the named file.
- README images: embed with `<p align="center">` and inline `<img>` tags, never
  inside Markdown tables (some renderers drop table images). Keep one row's
  total width at 800px or less to survive the 900px GitHub column.
- Verifying a file exists on GitHub: fetch `raw.githubusercontent.com/<owner>/<repo>/<branch>/<path>`,
  not the repository page (JS-rendered README content is not in the page source).

## SVG assets

- Before changing any layout in `assets/readme/*.svg`, estimate every text row
  at the **widest fallback font** in its stack and keep at least 20% clearance
  to the next element; glyph widths must never be eyeballed.
- `tools/svg-check.ps1` enforces the layout mechanically: ink bands, key colors,
  and negative-space probes (title/card gutter, card inner right gutter). A
  layout change must keep it GREEN; extend its probes when regions move.

## Workflow

- Prototypes live on the `prototype/showcli` branch. To move a file from that
  branch into main, export it with `git show prototype/showcli:<path> | Set-Content ...` —
  never `git checkout` the branch and copy: checkout deletes main-only
  directories (`tools/`, `src/`) from the working tree mid-copy.
- To edit prototype files while the main worktree keeps untracked `prototype/`,
  use a temporary worktree: `git worktree add <tmp> prototype/showcli`, copy the
  changed `prototype/` files in, commit there, then `git worktree remove <tmp> --force`.
  Never switch branches in the main worktree. `tools/check.ps1` skips `prototype/`.
