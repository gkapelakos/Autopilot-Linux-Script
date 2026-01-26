# Contributing to Autopilot

First off, thank you for considering contributing to Autopilot! It's people like you that make the Linux ecosystem awesome.

## How Can I Contribute?

### Reporting Bugs
- Check the issues tab to see if the bug has already been reported.
- If not, open a new issue. Include your Linux distribution, package manager, and steps to reproduce the crash.

### Suggesting Software
- Want to see more apps in the installer? Open an issue or a Pull Request!
- We aim to include software that is widely used and stable across distributions.

### Pull Requests
1. **Fork the repo** and create your branch from `main`.
2. **Keep it Bash**: We strictly avoid external dependencies like Python or TUI libraries. Use `tput` and ANSI escape codes.
3. **Test your changes**: Try to test on at least one other distribution (e.g., if you use Ubuntu, test on Fedora/Arch via VM/Docker) to ensure the logic remains agnostic.
4. **Follow the style**: Use the existing indentation (4 spaces) and commenting style.

## Script Structure

- `detect_pkg_manager()`: Logic for OS detection.
- `draw_ui()`: The main rendering loop.
- `draw_progress()`: Our custom progress bar implementation.
- `CATEGORY_APPS`: The associative array where all software lists are stored.

## Code of Conduct

Please be respectful and helpful in all interactions. Use inclusive language and prioritize the user experience.
