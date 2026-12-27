# Dotfiles

## Installation

- Clone repository to `~/dotfiles` (or any folder, e.g. `~/projects/dotfiles`: `dotsync` records
  where the checkout lives, and the sibling repos are expected next to it).
- Run `~/dotfiles/init` to clone the external repos (e.g. [dotvim](https://github.com/saaguero/dotvim) into `~/dotvim`).
- If you are using Mac:
  - `~/dotfiles/brew-init` to install the packages.
    On a Mac used as a remote node, `~/dotfiles/brew-init node` installs the short list in
    `mac/Brewfile-node` instead (no desktop apps).
  - `~/dotfiles/macos-init` to set up the macOS defaults.
- If you are using Arch Linux / Omarchy:
  - `~/dotfiles/pacman-init` to install the packages.
  - On Omarchy, after `dotsync`: `~/dotfiles/omarchy-init` to set the preferences Omarchy keeps as
    local state (Ghostty as default terminal, floating windows, hidden dock, no screensaver).
  - On an Omarchy machine used as a remote box: `~/dotfiles/omarchy-server-init` (never suspend,
    passwordless power off for `pc off`).
- Copy the dotfiles and configs with `~/dotfiles/dotsync`.

On any change, you need to re-run `dotsync` to apply the changes.

## LanguageTool

To set up a local LanguageTool instance with Spanish n-grams and fastText:

- Run `~/dotfiles/languagetool-init` (Homebrew mode, default).
- Run `~/dotfiles/languagetool-init --docker` to use Docker instead.

## Credits

- [Mathias Bynens](https://github.com/mathiasbynens/dotfiles/)
- [Nick Nisi](https://github.com/nicknisi/dotfiles)
- [ThePrimeagen](https://github.com/ThePrimeagen/dev)
