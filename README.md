# dotfiles

My shell, editor, terminal and window-manager configuration for macOS and Linux,
with one installer that symlinks everything into place. The look is
[Rosé Pine](https://rosepinetheme.com) throughout.

## Install

```bash
git clone git@github.com:4n3w/dotfiles.git ~/workspace/dotfiles
cd ~/workspace/dotfiles
bash dependencies.sh   # macOS only: Homebrew packages the configs expect
./install.sh
```

`install.sh` detects the OS and links only what applies to it. It is safe to
re-run:

- Anything already in place is skipped, never overwritten.
- Dangling symlinks are replaced.
- The `otp` and `theme` scripts are linked into `~/bin`.
- On macOS it also installs a launchd job that runs `gpg-agent`, so GUI pinentry
  keeps working after the terminal that first started the agent has quit.

Open `nvim` once afterwards so lazy.nvim can install the plugins.

### Servers

```bash
./install.sh --server
```

This links only what is useful over SSH: `.zshrc`, `.config/anew`, `.tmux.conf`,
`.vimrc`, `.config/nvim`, `.config/starship.toml` and the btop themes. It leaves
out desktop and terminal-app configs, atuin, and the scripts in `~/bin`. Aliases
for tools such as `eza` and `btop` are defined only where the tool is installed.

## What's here

### Everywhere

| Path | What it is |
| --- | --- |
| `.zshrc` | Homebrew, SDKMAN, starship, zoxide and atuin setup, opt-in tmux, and a Dhammapada verse for each new shell |
| `.config/anew/anew-init.sh` | Aliases and functions sourced by `.zshrc`: git, kubectl and terraform shortcuts, and modern replacements such as `eza`, `bat` and `btop` |
| `.config/nvim` | Neovim, with plugins managed by lazy.nvim (one file per plugin in `lua/plugins`) |
| `.tmux.conf` | Rosé Pine status bar with rounded separators, mouse support, image passthrough |
| `.config/ghostty/config` | Ghostty terminal |
| `.config/starship.toml` | Prompt |
| `.config/atuin` | Shell history, with a Rosé Pine theme |
| `.config/btop/themes` | Rosé Pine themes for btop; pick one once per machine in btop's options menu |
| `.vimrc` | The basics, for machines without Neovim |

### macOS

| Path | What it is |
| --- | --- |
| `.hammerspoon/init.lua` | Loads everything below |
| `.hammerspoon/Spoons/ShiftIt.spoon` | Window management hotkeys |
| `.hammerspoon/amphetamine.lua` | Menu bar icon that keeps the display awake |
| `.hammerspoon/ghostty_tmux.lua` | Menu bar ghost that opens a Ghostty window straight into tmux |
| `.hammerspoon/otp.lua` | Menu bar lock that copies MFA codes using the `otp` script |
| `Library/LaunchAgents` | The `gpg-agent` launchd job |

### Linux

| Path | What it is |
| --- | --- |
| `.config/sway/config` | Sway base config; per-machine overrides go in `config.d` (see its README) |
| `.config/foot/foot.ini` | Foot terminal |
| `.config/i3`, `.config/i3status` | i3 and its status bar |
| `.Xresources*` | X resources: a template plus Nord, Catppuccin Mocha and Rosé Pine themes |

### Not linked by the installer

These are tracked for reference, and `install.sh` leaves them alone:

- `.config/bat`, `.config/lsd`, `.config/zoxide`
- `configuration.nix` and `misc`, from an old NixOS machine
- `.tmux.conf-gruvbox` and `.vimrc-debian-wip`

## Scripts

### `otp`

Copies a TOTP code to the clipboard. Secrets live in the macOS login Keychain
and `oathtool` generates the codes.

```bash
otp add github    # store a base32 key or otpauth:// URI
otp github        # copy the current code
otp list
otp rm github
```

### `theme`

Switches the X resources theme on Linux. Run it with no arguments for an `fzf`
picker with a preview, or name a theme directly.

```bash
theme
theme rose-pine
theme list
theme current
```

### `msh`

A shell function (in `anew-init.sh`) for remote sessions that survive laptop
sleep and network changes. It connects with mosh and attaches to the host's
`main` tmux session, creating it if needed.

```bash
msh kpi04.local
```

The remote host needs `mosh` and `tmux` installed, and UDP ports 60000-61000
reachable from the client. A Mac acting as the server also needs Remote Login
turned on, and `mosh-server` allowed through the firewall: run
`fix_mosh_server` there, and again after Homebrew upgrades mosh.

## Machine-local settings

Secrets and anything specific to one machine go in `~/.zshrc.local`, which
`.zshrc` sources if it exists and which is ignored by git. Never put
credentials in this repo.

`~/.tmux.conf.local` does the same for tmux. It is read last, so it can override
anything in `.tmux.conf`.

Sway works the same way: machine-specific `output` and `input` settings are
dropped into `~/.config/sway/config.d/` rather than edited into the base
config.

## Neovim notes

- The leader key is space.
- `nvim-treesitter` is pinned to its frozen `master` branch.
  `lua/plugins/treesitter.lua` carries a small shim that keeps that branch
  working on Neovim 0.12.
- Markdown renders in the buffer with markview.nvim: `<leader>tm` toggles
  rendering, and `<leader>ts` opens a live preview in a split.
