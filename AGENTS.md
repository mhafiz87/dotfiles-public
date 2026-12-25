# AGENTS.md

Public dotfiles repo, tailored to the maintainer's workflow. Everything here is public: write every change as if a stranger will read and copy it.

## Commit messages

Every commit message follows [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/):

```text
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

- Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`
- Scope = the tool or directory touched, e.g. `feat(git): add delta config`
- Description: imperative mood, lowercase, no trailing period
- Breaking change: `!` after type/scope (`feat(git)!: ...`) or a `BREAKING CHANGE:` footer
- When in doubt about syntax, follow the spec link above — it is authoritative

## Finishing a task

When a task ends with file changes (added, modified, or removed):

1. Propose a commit message (Conventional Commits, see above) and ask the user to approve or edit it.
2. Ask whether to push.
3. Commit and/or push only after the user agrees.

## Hooks

- [prek](https://github.com/j178/prek) runs on every commit; config lives in `prek.toml`: built-in hygiene hooks, plus local `system` hooks running machine-installed tools (`shellcheck`, `rumdl`, `selene`, `emmylua_check`, `luafmt`).
- Fixer hooks (`trailing-whitespace`, `end-of-file-fixer`, `luafmt`) that rewrite files fail the commit: re-stage the fixed files and commit again.
- Style configs: Markdown → `.rumdl.toml`, Lua → `luafmt.toml`. Change rules there, not by editing hook args.
- After changing `prek.toml` or adding files, verify with `prek run --all-files`; it only checks git-tracked files, so a new file is skipped until committed — re-run it after committing a new file and commit any fixer rewrites as a follow-up.

## Content rules

- **Public repo:** never commit secrets, tokens, private keys, or machine-specific paths (usernames, absolute home paths). Use placeholders like `<YOUR_NAME>` instead.
- One directory per tool; keep a new config next to its tool's directory rather than at the repo root.
- Line endings are governed by `.gitattributes` (LF in the repo; `.ps1`/`.bat`/`.cmd` stay CRLF). Edit files in place and let Git normalize — never hand-convert line endings.
