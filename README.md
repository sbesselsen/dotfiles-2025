# Dotfiles with chezmoi

chezmoi manages the Zsh, Git, Starship, btop and bat configuration, plus the commands in `~/.local/bin` and the devcontainer templates in `~/.local/share/devcontainer-templates`. The paths use the standard home-directory layout (`~/.config`, `~/.local/share`).

## Set up

Install [chezmoi](https://www.chezmoi.io/install/), then run these commands as the user whose home directory you want to configure. From an existing checkout of this branch:

```sh
chezmoi --source "$PWD" diff
chezmoi --source "$PWD" apply
```

Once the `chezmoi` branch is available on the remote, you can instead set up chezmoi's default source directory and use `chezmoi update` for later changes:

```sh
chezmoi init --branch chezmoi https://github.com/sbesselsen/dotfiles-2025.git
chezmoi diff
chezmoi apply
```

Review the diff and back up or merge any local changes to files that are managed in full, particularly `~/.zshrc`, `~/.config/starship.toml`, and `~/.config/git/config`. The Git defaults go in `~/.config/git/config`; keep your identity and personal overrides in `~/.gitconfig`, which Git reads afterward. chezmoi sets the theme in `~/.config/btop/btop.conf` while preserving the other settings. It also downloads the pinned bat theme and builds its cache when `bat` or `batcat` is available.

If you used the old installer, switch to this branch in a separate checkout or back up the original config first. `chezmoi apply` replaces the old config symlinks with regular files. Any references to the old checkout's `scripts` directory in other shell startup files can be removed after you add `~/.local/bin` to your `PATH` (the managed Zsh config already does this).

## Optional machine setup

From the source checkout (`cd "$(chezmoi source-path)/.."` if you used the remote setup), run `./install.sh` for the tools. It uses the distro's enabled repositories on Ubuntu/Debian and Alpine, or Homebrew on macOS. On Ubuntu, enable `universe` for more tools; on Alpine, enable `community` for **your Alpine release** if needed. Package availability varies by release and architecture. For example, older Ubuntu releases ship `batcat` and `fdfind` and may not have `eza`.

On Linux, `install.sh` keeps an existing Starship on your `PATH`, or installs the distro package if available. If there is no package (for example, Ubuntu 24.04), it downloads a pinned, checksum-verified Starship release to install in `/usr/local/bin`. The upstream fallback covers x86-64, ARM64, 32-bit ARM hard-float, and 32-bit x86.

If you install bat after applying your dotfiles, run the same `chezmoi apply` command again to build the theme cache. Run `tldr --update` if you want to populate the optional TLDR cache, and start `zsh` to use the configuration. Changing your login shell is a separate choice. If you use asdf and want it to defer to system Node.js outside your projects, run `asdf set -u nodejs system` once with a current asdf and the Node.js plugin installed.

- `init-devcontainer lean` and `init-devcontainer nodejs` copy the chosen template into the current project. Starting a devcontainer requires a separate container runtime and devcontainer client.
- `kube-external-forward` needs Bash, `kubectl`, and a Kubernetes context with the necessary permissions.
- `share` needs PHP, AWS CLI, and the configured S3 bucket and AWS profile. It prints the URL on Linux; on macOS it also uses the clipboard and shows a notification.

## Try it in Docker

From the repository root, build either image (or both):

```sh
docker build -f docker/Dockerfile --build-arg BASE_IMAGE=alpine:3.22 -t dotfiles-test:alpine .
docker build -f docker/Dockerfile --build-arg BASE_IMAGE=ubuntu:24.04 -t dotfiles-test:ubuntu .
```

Run `docker run --rm -it dotfiles-test:alpine` or `docker run --rm -it dotfiles-test:ubuntu`. Both use `install.sh` to install the tools and open a UTF-8 shell as `tester` with chezmoi installed. Inside the container:

```sh
chezmoi diff
chezmoi apply
exec zsh
```

To try a bundled template from Zsh, run `mkdir -p ~/demo && cd ~/demo && init-devcontainer nodejs`. Each new container starts with a fresh home.

## Possible improvements

- Add CI smoke tests that apply to clean Ubuntu LTS and Alpine homes and start Zsh with and without the optional tools.
- Offer a verified upstream install for eza on hosts where the distro package is unavailable.
- Make the S3 bucket and AWS profile configurable before sharing this setup with other users.
