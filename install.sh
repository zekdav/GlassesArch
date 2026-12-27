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
ME="$(id -un)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d%H%M%S)"
TMP_DIR=""
SUDOERS_TMP="/etc/sudoers.d/99-glassesarch-tmp"

sudo -v
printf '%s ALL=(ALL:ALL) NOPASSWD: ALL\n' "$ME" | sudo tee "$SUDOERS_TMP" >/dev/null
sudo chmod 0440 "$SUDOERS_TMP"
sudo visudo -cf "$SUDOERS_TMP" >/dev/null || { sudo rm -f "$SUDOERS_TMP"; exit 1; }

cleanup() {
	[[ -n "$TMP_DIR" ]] && rm -rf "$TMP_DIR"
	[[ -e "$SUDOERS_TMP" ]] && sudo rm -f "$SUDOERS_TMP" 2>/dev/null || true
}
trap cleanup EXIT

pacman_pkgs=(
	base-devel git
	hyprland hypridle hyprlock hyprsunset hyprpm hyprland-qt-support xdg-desktop-portal-hyprland
	polkit-gnome wl-clipboard cliphist libnotify grim slurp satty brightnessctl
	waybar rofi wofi kitty swaync matugen starship zsh yazi neovim
	pipewire pipewire-alsa pipewire-pulse wireplumber pavucontrol playerctl
	networkmanager nm-connection-editor bluez bluez-utils blueman lm_sensors
	ffmpeg imagemagick socat python psmisc
	tesseract tesseract-data-eng tesseract-data-rus
	ripgrep fd unzip
	sddm qt5-graphicaleffects qt5-quickcontrols qt5-quickcontrols2 qt5-svg
	adw-gtk-theme papirus-icon-theme gsettings-desktop-schemas
	cantarell-fonts inter-font noto-fonts-emoji ttf-jetbrains-mono-nerd
)

mapfile -t missing_pacman < <(pacman -T "${pacman_pkgs[@]}" 2>/dev/null || true)
if (( ${#missing_pacman[@]} )); then
	sudo pacman -Syu --needed --noconfirm "${missing_pacman[@]}"
fi

aur_pkgs=(
	hyprqt6engine hyprsnow colloid-hyprcursor waybar-mpris-git
	mpvpaper waypaper wlogout timg ttf-intel-one-mono plasma-framework5
)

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
	aur_flags=(--needed --noconfirm)
	if [[ "$aur" == "yay" ]]; then
		aur_flags+=(--removemake --cleanafter)
	fi
	"$aur" -S "${aur_flags[@]}" "${missing_aur[@]}"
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

sed -i "s|/home/zek|$HOME|g" "$HOME/.config/swaync/config.json" "$HOME/.config/wofi/clipboard.conf" "$HOME/.config/wofi/clipboard.css"
rm -rf "$HOME/.config/hypr/scripts/tools/__pycache__"
chmod +x "$HOME/.config/hypr/scripts/"*.sh "$HOME/.config/hypr/scripts/tools/"{dynamic,expand,notif,start_dyn} "$HOME/.config/wofi/"*.sh

python3 - "$HOME/.config/hypr/components/monitors.lua" <<'PY'
import glob, json, os, re, struct, subprocess, sys

out_path = sys.argv[1]
monitors = []

try:
    raw = subprocess.check_output(["hyprctl", "monitors", "all", "-j"], text=True, stderr=subprocess.DEVNULL)
    data = json.loads(raw)
    for m in data:
        name = m.get("name", "")
        if not name:
            continue
        w = int(m.get("width", 0) or 0)
        h = int(m.get("height", 0) or 0)
        hz = round(float(m.get("refreshRate", 0) or 0))
        best_hz = hz
        for am in m.get("availableModes", []):
            mm = re.match(r"^(\d+)x(\d+)@(\d+(?:\.\d+)?)Hz$", am)
            if mm and int(mm.group(1)) == w and int(mm.group(2)) == h:
                best_hz = max(best_hz, round(float(mm.group(3))))
        mode = f"{w}x{h}@{best_hz}" if (w and h and best_hz) else (f"{w}x{h}" if (w and h) else "preferred")
        scale = m.get("scale", "auto")
        monitors.append((name, mode, "0x0" if not monitors else "auto", scale))
except Exception:
    pass

if not monitors:
    def parse_edid(edid):
        res = []
        def add_dtd(off):
            if off + 18 > len(edid):
                return
            clk = struct.unpack_from("<H", edid, off)[0] * 10000
            if clk == 0:
                return
            ha = edid[off + 2] | ((edid[off + 4] >> 4) << 8)
            hb = edid[off + 3] | ((edid[off + 4] & 0xF) << 8)
            va = edid[off + 5] | ((edid[off + 7] >> 4) << 8)
            vb = edid[off + 6] | ((edid[off + 7] & 0xF) << 8)
            if ha and va and (ha + hb) and (va + vb):
                res.append((ha, va, round(clk / ((ha + hb) * (va + vb)))))
        if len(edid) >= 128:
            for off in (54, 72, 90, 108):
                add_dtd(off)
        pos = 128
        while pos + 128 <= len(edid):
            tag = edid[pos]
            if tag == 0x02:
                dtd_off = edid[pos + 2]
                if 4 <= dtd_off < 128:
                    off = pos + dtd_off
                    while off + 18 <= pos + 127:
                        add_dtd(off)
                        off += 18
            elif tag == 0x70:
                ver = edid[pos + 1]
                i = pos + 5
                end = min(pos + 5 + edid[pos + 2], pos + 127)
                while i + 3 <= end:
                    btag = edid[i]
                    blen = edid[i + 2]
                    if i + 3 + blen > pos + 128:
                        break
                    if btag == 0x03:
                        for k in range(i + 3, i + 3 + blen, 20):
                            if k + 20 > i + 3 + blen:
                                break
                            pclk = (edid[k] | (edid[k + 1] << 8) | (edid[k + 2] << 16)) * 10000
                            ha = (edid[k + 4] | (edid[k + 5] << 8)) + 1
                            hb = (edid[k + 6] | (edid[k + 7] << 8)) + 1
                            va = (edid[k + 12] | (edid[k + 13] << 8)) + 1
                            vb = (edid[k + 14] | (edid[k + 15] << 8)) + 1
                            if pclk and (ha + hb) and (va + vb):
                                res.append((ha, va, round(pclk / ((ha + hb) * (va + vb)))))
                    elif btag == 0x22 and ver >= 0x20:
                        for k in range(i + 3, i + 3 + blen, 20):
                            if k + 20 > i + 3 + blen:
                                break
                            pclk = ((edid[k] | (edid[k + 1] << 8) | (edid[k + 2] << 16)) + 1) * 1000
                            ha = (edid[k + 4] | (edid[k + 5] << 8)) + 1
                            hb = (edid[k + 6] | (edid[k + 7] << 8)) + 1
                            va = (edid[k + 12] | (edid[k + 13] << 8)) + 1
                            vb = (edid[k + 14] | (edid[k + 15] << 8)) + 1
                            if pclk and (ha + hb) and (va + vb):
                                res.append((ha, va, round(pclk / ((ha + hb) * (va + vb)))))
                    i += 3 + blen
            pos += 128
        return res

    for st in sorted(glob.glob("/sys/class/drm/card*-*/status")):
        try:
            if open(st).read().strip() != "connected":
                continue
        except OSError:
            continue
        d = os.path.dirname(st)
        name = os.path.basename(d).split("-", 1)[1]
        modes = []
        try:
            modes = [m.strip() for m in open(f"{d}/modes") if m.strip()]
        except OSError:
            pass
        mode = "preferred"
        if modes:
            mm = re.match(r"^(\d+)x(\d+)", modes[0])
            if mm:
                w, h = int(mm.group(1)), int(mm.group(2))
                edid = b""
                try:
                    edid = open(f"{d}/edid", "rb").read()
                except OSError:
                    pass
                hzs = [hz for (ew, eh, hz) in parse_edid(edid) if ew == w and eh == h]
                mode = f"{w}x{h}@{max(hzs)}" if hzs else f"{w}x{h}"
        monitors.append((name, mode, "0x0" if not monitors else "auto", "auto"))

if not monitors:
    monitors.append(("", "preferred", "auto", "auto"))

blocks = []
for name, mode, pos, scale in monitors:
    scale_val = f'"{scale}"' if isinstance(scale, str) else str(scale)
    blocks.append(
        "hl.monitor({\n"
        f'    output = "{name}",\n'
        f'    mode = "{mode}",\n'
        f'    position = "{pos}",\n'
        f"    scale = {scale_val},\n"
        "})"
    )

with open(out_path, "w", encoding="utf-8") as f:
    f.write("\n\n".join(blocks) + "\n")
PY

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
sudo chown -R "$ME:$ME" /usr/share/sddm/themes/WhiteSur
printf '[Theme]\nCurrent=WhiteSur\n' | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null

hyprpm_out="$(hyprpm list 2>/dev/null | sed -r 's/\x1B\[[0-9;]*[mK]//g' || true)"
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
if [[ "$(getent passwd "$ME" | cut -d: -f7)" != "$zsh_bin" ]]; then
	sudo chsh -s "$zsh_bin" "$ME"
fi

[[ -d "$BACKUP" ]] && echo "backup: $BACKUP"
trap - EXIT
[[ -n "$TMP_DIR" ]] && rm -rf "$TMP_DIR"
sudo sh -c "rm -f '$SUDOERS_TMP' && systemctl reboot"
