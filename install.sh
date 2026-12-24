#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
	echo "Run as regular user, not root" >&2
	exit 1
fi

if ! command -v pacman >/dev/null 2>&1; then
	echo "Arch Linux required" >&2
	exit 1
fi

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d%H%M%S)"
TMP_DIR=""

sudo -v
while true; do
	sudo -n true
	sleep 60
	kill -0 "$$" 2>/dev/null || exit
done 2>/dev/null &
SUDO_PID=$!
trap 'kill "$SUDO_PID" 2>/dev/null || true; [[ -n "$TMP_DIR" ]] && rm -rf "$TMP_DIR"' EXIT

pacman_pkgs=(
	base-devel git
	hyprland hypridle hyprlock hyprsunset hyprpm hyprland-qt-support xdg-desktop-portal-hyprland
	polkit-gnome dbus wl-clipboard libnotify grim slurp satty brightnessctl
	waybar rofi kitty swaync matugen starship zsh yazi neovim nautilus firefox-developer-edition
	pipewire pipewire-alsa pipewire-audio pipewire-pulse wireplumber pavucontrol playerctl
	networkmanager network-manager-applet nm-connection-editor bluez bluez-utils blueman lm_sensors
	ffmpeg imagemagick socat python util-linux psmisc coreutils
	tesseract tesseract-data-eng tesseract-data-rus gvfs
	ripgrep fd unzip 7zip jq poppler nodejs npm jdk-openjdk dotnet-sdk clang tree-sitter-cli
	sddm qt5ct qt6ct kvantum kvantum-qt5 qt5-graphicaleffects qt5-quickcontrols qt5-quickcontrols2 qt5-svg
	adw-gtk-theme papirus-icon-theme gsettings-desktop-schemas nwg-look swaybg
	cantarell-fonts inter-font noto-fonts noto-fonts-emoji ttf-fira-code ttf-jetbrains-mono-nerd ttf-nerd-fonts-symbols
	mullvad-vpn
)

if [[ -r /sys/class/dmi/id/sys_vendor ]] && grep -qi asus /sys/class/dmi/id/sys_vendor && ! pacman -Qi tlp >/dev/null 2>&1; then
	pacman_pkgs+=(asusctl)
fi

mapfile -t missing_pacman < <(pacman -T "${pacman_pkgs[@]}" 2>/dev/null || true)
if (( ${#missing_pacman[@]} )); then
	sudo pacman -Syu --needed --noconfirm "${missing_pacman[@]}"
fi

aur_pkgs=(
	hyprqt6engine hyprsnow colloid-hyprcursor waybar-mpris-git
	mpvpaper waypaper wlogout timg ttf-intel-one-mono plasma-framework5
)

if [[ ! -d /usr/share/icons/Bibata-Modern-Classic ]]; then
	aur_pkgs+=(bibata-cursor-theme-bin)
fi

mapfile -t missing_aur < <(pacman -T "${aur_pkgs[@]}" 2>/dev/null || true)
if (( ${#missing_aur[@]} )); then
	aur=""
	for h in yay paru; do
		if command -v "$h" >/dev/null 2>&1; then
			aur="$h"
			break
		fi
	done
	if [[ -z "$aur" ]]; then
		TMP_DIR="$(mktemp -d)"
		git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$TMP_DIR/yay-bin"
		(cd "$TMP_DIR/yay-bin" && makepkg -si --noconfirm)
		aur="yay"
	fi
	"$aur" -S --needed --noconfirm "${missing_aur[@]}"
fi

mkdir -p "$HOME/.config" "$HOME/Pictures/wallpapers"

backup_item() {
	local target="$1"
	local rel="$2"
	if [[ -e "$target" || -L "$target" ]]; then
		mkdir -p "$BACKUP/$(dirname "$rel")"
		mv "$target" "$BACKUP/$rel"
	fi
}

shopt -s dotglob nullglob
for src in "$ROOT/.config/"*; do
	name="$(basename "$src")"
	backup_item "$HOME/.config/$name" ".config/$name"
	cp -a "$src" "$HOME/.config/$name"
done
shopt -u dotglob nullglob

backup_item "$HOME/.zshrc" ".zshrc"
cp -a "$ROOT/.zshrc" "$HOME/.zshrc"

sed -i "s|/home/zek|$HOME|g" "$HOME/.config/swaync/config.json"
rm -rf "$HOME/.config/hypr/scripts/tools/__pycache__"
chmod +x "$HOME/.config/hypr/scripts/"*.sh "$HOME/.config/hypr/scripts/tools/"{dynamic,expand,notif,start_dyn}

cp -a --update=none "$ROOT/Pictures/wallpapers/." "$HOME/Pictures/wallpapers/"

if [[ ! -f "$HOME/.config/waypaper/config.ini" ]]; then
	mkdir -p "$HOME/.config/waypaper"
	cat > "$HOME/.config/waypaper/config.ini" <<'EOF'
[Settings]
language = en
backend = mpvpaper
folder = ~/Pictures/wallpapers
monitors = All
wallpaper = 
fill = fill
sort = name
mpvpaper_sound = False
mpvpaper_options = --idle=yes --loop-file=inf
EOF
fi

sudo mkdir -p /usr/share/sddm/themes/WhiteSur /etc/sddm.conf.d
sudo cp -a "$ROOT/usr/share/sddm/themes/WhiteSur/." /usr/share/sddm/themes/WhiteSur/
sudo chown -R "$USER:$USER" /usr/share/sddm/themes/WhiteSur
printf '[Theme]\nCurrent=WhiteSur\n' | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null

hyprpm_out="$(hyprpm list 2>/dev/null || true)"
need_reload=0
if ! grep -q "Plugin hyprglass" <<<"$hyprpm_out" || ! grep -q "Plugin scrolloverview" <<<"$hyprpm_out"; then
	hyprpm update
	if ! grep -q "Plugin hyprglass" <<<"$hyprpm_out"; then
		{ yes || true; } | hyprpm add https://github.com/hyprnux/hyprglass
	fi
	if ! grep -q "Plugin scrolloverview" <<<"$hyprpm_out"; then
		{ yes || true; } | hyprpm add https://github.com/yayuuu/hyprland-scroll-overview.git
	fi
	need_reload=1
fi
if ! grep -A1 "Plugin hyprglass" <<<"$hyprpm_out" | grep -q "enabled: true"; then
	hyprpm enable hyprglass >/dev/null 2>&1 || true
	need_reload=1
fi
if ! grep -A1 "Plugin scrolloverview" <<<"$hyprpm_out" | grep -q "enabled: true"; then
	hyprpm enable scrolloverview >/dev/null 2>&1 || true
	need_reload=1
fi
if (( need_reload )) && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
	hyprpm reload >/dev/null 2>&1 || true
fi

if [[ ! -d "$HOME/.local/share/nvim/lazy/lazy.nvim" ]]; then
	nvim --headless "+Lazy! restore" +qa || true
fi

if [[ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]]; then
	gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' || true
	gsettings set org.gnome.desktop.interface gtk-theme 'adw-gtk3-dark' || true
	gsettings set org.gnome.desktop.interface icon-theme 'Papirus-Light' || true
	if [[ -d /usr/share/icons/Bibata-Modern-Classic || -d "$HOME/.local/share/icons/Bibata-Modern-Classic" ]]; then
		gsettings set org.gnome.desktop.interface cursor-theme 'Bibata-Modern-Classic' || true
	fi
else
	dbus-run-session -- bash -c '
		gsettings set org.gnome.desktop.interface color-scheme "prefer-dark"
		gsettings set org.gnome.desktop.interface gtk-theme "adw-gtk3-dark"
		gsettings set org.gnome.desktop.interface icon-theme "Papirus-Light"
		[[ -d /usr/share/icons/Bibata-Modern-Classic || -d "$HOME/.local/share/icons/Bibata-Modern-Classic" ]] && gsettings set org.gnome.desktop.interface cursor-theme "Bibata-Modern-Classic" || true
	' || true
fi

enable_units=()
for u in NetworkManager bluetooth; do
	systemctl is-enabled --quiet "$u" || enable_units+=("$u")
done
if (( ${#enable_units[@]} )); then
	sudo systemctl enable --now "${enable_units[@]}"
fi
systemctl is-enabled --quiet sddm || sudo systemctl enable --force sddm

zsh_bin="$(command -v zsh)"
if [[ "$(getent passwd "$USER" | cut -d: -f7)" != "$zsh_bin" ]]; then
	sudo chsh -s "$zsh_bin" "$USER"
fi

[[ -d "$BACKUP" ]] && echo "backup: $BACKUP"
