# dotfiles-public

My personal dotfiles and shell/tooling configuration, shared publicly for convenience and reference. These are tailored to **my** workflow — feel free to read, fork, or borrow, but they are not maintained as general-purpose packages.

## What's inside

| Path | Purpose |
| --- | --- |
| `git/` | Git configuration (`.gitconfig`, aliases, ignore rules) |
| `shell/` | Shell configuration (bash/zsh/PowerShell profiles, functions, aliases) |
| `neovim/` | Neovim configuration (init.lua, lua/, after/) |
| `terminal/` | Terminal emulator config (Windows Terminal, etc.) |
| `scripts/` | Helper scripts for setup and daily use |

> Adjust the table above as the repo grows — keep one directory per tool.

## Prerequisites

- [Git](https://git-scm.com/) 2.54+ (for modern hook registration)

- [prek](https://github.com/j178/prek) — a fast, single-binary pre-commit replacement:

  ```sh
  cargo install --locked prek
  ```

  Or see the [prek install docs](https://prek.j178.dev/installation/) for other options.

- Lint/format tools used by the local hooks (must be on `PATH` on any machine that commits):
  [shellcheck](https://github.com/koalaman/shellcheck),
  [rumdl](https://github.com/rvben/rumdl),
  [selene](https://github.com/Kampfkarren/selene),
  [emmylua_check + luafmt](https://github.com/EmmyLuaLs/emmylua-analyzer-rust)

## Setup

```sh
git clone https://github.com/mhafiz87/dotfiles-public.git
cd dotfiles-public

# Install the git hook so checks run on every commit
prek install
```

Then apply the configs you want. Common approaches:

- **Symlink** files into place (e.g. `ln -s $(pwd)/git/.gitconfig ~/.gitconfig`)
- **Copy** them manually
- Run a setup script once one is added (e.g. `scripts/install.ps1` / `scripts/install.sh`)

<details>
<summary><strong>Neovim</strong> — symlink <code>neovim/</code> into place</summary>

Keep the Neovim config in `neovim/` inside this repo (create it if missing), then link it where Neovim looks for it.

**Windows 11 (PowerShell)** — creates a junction at `%LOCALAPPDATA%\nvim`; junctions need no admin rights (use `-ItemType SymbolicLink` instead if Developer Mode is on):

```powershell
# Adjust to wherever you cloned this repo
$repo = "C:\Users\<YOU>\dotfiles-public"
$src  = Join-Path $repo "neovim"
$link = Join-Path $env:LOCALAPPDATA "nvim"

if (-not (Test-Path $src)) { throw "Neovim config not found: $src" }

if (Test-Path $link) {
    if ((Get-Item $link -Force).LinkType) { Write-Host "Already linked: $link" }
    else { throw "$link exists and is not a link — move it aside first" }
} else {
    New-Item -ItemType Junction -Path $link -Target $src | Out-Null
    Write-Host "Linked $link -> $src"
}
```

**Linux (bash)** — creates a symlink at `~/.config/nvim`:

```sh
# Adjust to wherever you cloned this repo
repo="$HOME/dotfiles-public"
src="$repo/neovim"
link="$HOME/.config/nvim"

[ -d "$src" ] || { echo "Neovim config not found: $src" >&2; exit 1; }

if [ -e "$link" ] && [ ! -L "$link" ]; then
    echo "$link exists and is not a symlink — move it aside first" >&2
    exit 1
fi

mkdir -p "$(dirname "$link")"
ln -sfn "$src" "$link"
echo "Linked $link -> $src"
```

</details>

## Working with this repo

```sh
# Run all hooks against every file (useful after changing configs)
prek run --all-files

# Run hooks only on staged changes
prek run

# Run a single hook
prek run trailing-whitespace
```

### Hooks

This repo uses [prek](https://github.com/j178/prek) (drop-in `pre-commit` replacement). The config lives in [`prek.toml`](prek.toml), in two groups.

**Built-in hygiene hooks** (Rust-native, offline, no extra toolchains):

- `trailing-whitespace` — strips trailing whitespace
- `end-of-file-fixer` — ensures files end with a newline
- `check-added-large-files` — blocks accidental large files
- `check-yaml` / `check-toml` / `check-json` — syntax validation
- `check-merge-conflict` — catches unresolved merge markers
- `detect-private-key` — warns about committed private keys
- `check-case-conflict` / `check-illegal-windows-names` — filesystem safety on Windows

**Local linter/formatter hooks** (run binaries from `PATH`, see prerequisites):

| Hook | Covers | Mode |
| --- | --- | --- |
| `shellcheck` | shell scripts | lint |
| `rumdl` | Markdown (config: [`.rumdl.toml`](.rumdl.toml)) | lint |
| `selene` | Lua | lint |
| `emmylua-check` | Lua (EmmyLua diagnostics) | lint |
| `luafmt` | Lua (config: [`luafmt.toml`](luafmt.toml)) | **format in place** |

A commit that introduces unformatted Lua fails once with "files were modified" — re-stage and commit again.

To add more hooks, pin a remote hook repo or add another local hook in `prek.toml` (see [prek configuration docs](https://prek.j178.dev/configuration/)), then run `prek run --all-files` once to verify.

## Line endings

[`.gitattributes`](.gitattributes) normalizes everything to **LF** in the repository, with exceptions:

- `.ps1`, `.bat`, `.cmd` → kept as **CRLF** (Windows scripts)
- `.sh` and other Unix scripts → always **LF**

If you edit on Windows, don't fight the normalization — let Git handle it and don't enable `core.autocrlf=true` globally for this repo unless you know why.

## What I intentionally keep out

See [`.gitignore`](.gitignore): machine-specific secrets, keys, tokens, `.env` files, editor caches, and OS junk never get committed. Never commit credentials to a public repo — double-check before pushing.

## License

No license specified — assume **all rights reserved** unless stated otherwise. Borrowing/snippets are fine; wholesale adoption is on you.
