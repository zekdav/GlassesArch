#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
	echo "Run as regular user, not root" >&2
	exit 1
fi

for cmd in pacman git python3; do
	if ! command -v "$cmd" >/dev/null 2>&1; then
		echo "Missing required command: $cmd" >&2
		exit 1
	fi
done

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ME="$(id -un)"
BACKUP="$HOME/.dotfiles-backup-$(date +%Y%m%d%H%M%S)"
STATE_FILE="$HOME/.local/state/glassesarch/synced.json"
TMP_DIR=""
SUDOERS_TMP="/etc/sudoers.d/99-glassesarch-tmp"
SUDO_READY=0

NO_PULL=0
NO_PKGS=0
FORCE=0
FORCE_PLUGINS=0
ORIG_ARGS=("$@")

usage() {
	cat <<'EOF'
Usage: ./update.sh [options]

Options:
  --no-pull    Skip git pull (apply local repo state only)
  --no-pkgs    Skip checking/installing missing pacman and AUR packages
  --force      Overwrite locally modified config files (backup still created)
  --plugins    Run hyprpm update even if plugins are already installed
  -h, --help   Show this help
EOF
}

while (( $# )); do
	case "$1" in
		--no-pull) NO_PULL=1 ;;
		--no-pkgs) NO_PKGS=1 ;;
		--force) FORCE=1 ;;
		--plugins) FORCE_PLUGINS=1 ;;
		-h|--help)
			usage
			exit 0
			;;
		*)
			echo "Unknown option: $1" >&2
			usage >&2
			exit 1
			;;
	esac
	shift
done

cleanup() {
	[[ -n "$TMP_DIR" ]] && rm -rf "$TMP_DIR"
	if (( SUDO_READY )) && [[ -e "$SUDOERS_TMP" ]]; then
		sudo rm -f "$SUDOERS_TMP" 2>/dev/null || true
	fi
}
trap cleanup EXIT

ensure_sudo() {
	if (( SUDO_READY )); then
		return 0
	fi
	sudo -v
	printf '%s ALL=(ALL:ALL) NOPASSWD: ALL\n' "$ME" | sudo tee "$SUDOERS_TMP" >/dev/null
	sudo chmod 0440 "$SUDOERS_TMP"
	sudo visudo -cf "$SUDOERS_TMP" >/dev/null || { sudo rm -f "$SUDOERS_TMP"; exit 1; }
	SUDO_READY=1
}

pull_repo() {
	if ! git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
		echo "==> Skipping git pull ($ROOT is not a git repository)"
		return 0
	fi

	local branch upstream remote remote_branch local_rev remote_rev old_self new_self stashed=0
	branch="$(git -C "$ROOT" symbolic-ref --short -q HEAD || true)"
	if [[ -z "$branch" ]]; then
		echo "Detached HEAD in $ROOT; checkout a branch or pass --no-pull" >&2
		exit 1
	fi

	upstream="$(git -C "$ROOT" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || true)"
	if [[ -z "$upstream" ]]; then
		if git -C "$ROOT" show-ref --verify --quiet "refs/remotes/origin/$branch"; then
			upstream="origin/$branch"
		else
			echo "==> No upstream configured for '$branch'; skipping git pull"
			return 0
		fi
	fi

	remote="${upstream%%/*}"
	remote_branch="${upstream#*/}"
	old_self="$(sha256sum "$ROOT/update.sh" | awk '{print $1}')"

	echo "==> Checking updates from $upstream..."
	git -C "$ROOT" fetch --prune "$remote"

	local_rev="$(git -C "$ROOT" rev-parse HEAD)"
	remote_rev="$(git -C "$ROOT" rev-parse "$upstream")"

	if [[ "$local_rev" == "$remote_rev" ]]; then
		echo "    Repository is already up to date."
		return 0
	fi

	if ! git -C "$ROOT" merge-base --is-ancestor "$local_rev" "$remote_rev"; then
		if git -C "$ROOT" merge-base --is-ancestor "$remote_rev" "$local_rev"; then
			echo "    Local branch '$branch' is ahead of $upstream; skipping pull."
			return 0
		fi
		echo "Local branch '$branch' has diverged from $upstream. Resolve manually or use --no-pull." >&2
		exit 1
	fi

	if [[ -n "$(git -C "$ROOT" status --porcelain)" ]]; then
		if [[ -t 0 ]]; then
			read -r -p "Uncommitted changes in $ROOT. Stash them, pull, and re-apply? [y/N] " ans
			if [[ "${ans,,}" != "y" && "${ans,,}" != "yes" ]]; then
				echo "Aborted. Commit/stash changes or run with --no-pull." >&2
				exit 1
			fi
			git -C "$ROOT" stash push -u -m "update.sh auto-stash $(date +%Y%m%d%H%M%S)"
			stashed=1
		else
			echo "Uncommitted changes in $ROOT; commit/stash first or run with --no-pull." >&2
			exit 1
		fi
	fi

	git -C "$ROOT" pull --ff-only "$remote" "$remote_branch"

	if (( stashed )); then
		if ! git -C "$ROOT" stash pop; then
			echo "Warning: stash pop had conflicts in $ROOT; resolve them manually." >&2
		fi
	fi

	new_self="$(sha256sum "$ROOT/update.sh" | awk '{print $1}')"
	if [[ "$old_self" != "$new_self" && "${_GLASSESARCH_REEXEC:-0}" != "1" ]]; then
		echo "==> update.sh itself was updated; restarting with new version..."
		exec env _GLASSESARCH_REEXEC=1 "$ROOT/update.sh" --no-pull ${ORIG_ARGS[@]+"${ORIG_ARGS[@]}"}
	fi
}

sync_packages() {
	echo "==> Checking required packages..."
	local pkg_list
	pkg_list="$(python3 - "$ROOT/install.sh" <<'PY'
import re, shlex, sys

with open(sys.argv[1], encoding="utf-8") as f:
    txt = f.read()

def extract(name):
    m = re.search(rf"^\s*{name}=\(([^)]*)\)", txt, re.M)
    if not m:
        return []
    lines = [line.split("#", 1)[0] for line in m.group(1).splitlines()]
    return shlex.split(" ".join(lines))

print("PACMAN:" + " ".join(extract("pacman_pkgs")))
print("AUR:" + " ".join(extract("aur_pkgs")))
PY
)"
	local -a pacman_pkgs=() aur_pkgs=() missing_pacman=() missing_aur=()
	local line
	while IFS= read -r line; do
		if [[ "$line" == PACMAN:* ]]; then
			read -r -a pacman_pkgs <<<"${line#PACMAN:}"
		elif [[ "$line" == AUR:* ]]; then
			read -r -a aur_pkgs <<<"${line#AUR:}"
		fi
	done <<<"$pkg_list"

	if (( ${#pacman_pkgs[@]} )); then
		mapfile -t missing_pacman < <(pacman -T "${pacman_pkgs[@]}" 2>/dev/null || true)
		if (( ${#missing_pacman[@]} )); then
			echo "    Installing missing pacman packages: ${missing_pacman[*]}"
			ensure_sudo
			sudo pacman -Syu --needed --noconfirm "${missing_pacman[@]}"
		fi
	fi

	if (( ${#aur_pkgs[@]} )); then
		mapfile -t missing_aur < <(pacman -T "${aur_pkgs[@]}" 2>/dev/null || true)
		if (( ${#missing_aur[@]} )); then
			echo "    Installing missing AUR packages: ${missing_aur[*]}"
			ensure_sudo
			local aur="" h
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
			local -a aur_flags=(--needed --noconfirm)
			if [[ "$aur" == "yay" ]]; then
				aur_flags+=(--removemake --cleanafter)
			fi
			"$aur" -S "${aur_flags[@]}" "${missing_aur[@]}"
		fi
	fi

	if (( ${#missing_pacman[@]} == 0 && ${#missing_aur[@]} == 0 )); then
		echo "    All packages are up to date."
	fi
}

generate_monitors() {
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

os.makedirs(os.path.dirname(out_path), exist_ok=True)
with open(out_path, "w", encoding="utf-8") as f:
    f.write("\n\n".join(blocks) + "\n")
PY
}

sync_configs() {
	echo "==> Syncing dotfiles..."
	mkdir -p "$HOME/.config" "$HOME/Pictures/wallpapers"

	local sync_report
	sync_report="$(python3 - "$ROOT" "$HOME" "$BACKUP" "$STATE_FILE" "$FORCE" <<'PY'
import hashlib, json, os, shutil, stat, sys

root, home, backup, state_file, force = sys.argv[1:6]
force = (force == "1")

PRESERVE_IF_EXISTS = {
    ".config/hypr/components/monitors.lua",
    ".config/hypr/scripts/tools/latest_notif",
}
PRESERVE_PREFIXES = (
    ".config/hypr/store/",
)
MATUGEN_OUTPUTS = {
    ".config/hypr/colors.lua",
    ".config/hypr/colors-wallust.conf",
    ".config/kitty/colors.conf",
    ".config/rofi/colors.rasi",
    ".config/swaync/colors.css",
    ".config/waybar/colors.css",
    ".config/wlogout/colors.css",
}

def sha_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()

def sha_file(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

def is_excluded(rel: str) -> bool:
    parts = rel.split("/")
    return "__pycache__" in parts or rel.endswith(".pyc")

def is_preserve_only(rel: str) -> bool:
    return rel in PRESERVE_IF_EXISTS or any(rel.startswith(p) for p in PRESERVE_PREFIXES)

def render_content(data: bytes) -> bytes:
    if b"\x00" not in data and b"/home/zek" in data:
        return data.replace(b"/home/zek", home.encode("utf-8"))
    return data

prev_state = {"files": {}}
if os.path.exists(state_file):
    try:
        with open(state_file, encoding="utf-8") as f:
            loaded = json.load(f)
            if isinstance(loaded, dict) and isinstance(loaded.get("files"), dict):
                prev_state = loaded
    except Exception:
        pass

prev_files = prev_state["files"]
new_files = {}
changed_top = set()
changed_paths = set()
backup_used = False

def backup_existing(rel: str):
    global backup_used
    dest = os.path.join(home, rel)
    if not (os.path.lexists(dest)):
        return
    bpath = os.path.join(backup, rel)
    os.makedirs(os.path.dirname(bpath), exist_ok=True)
    if os.path.islink(dest) or os.path.isfile(dest):
        shutil.move(dest, bpath)
    elif os.path.isdir(dest):
        shutil.move(dest, bpath)
    backup_used = True

def record_change(rel: str):
    changed_paths.add(rel)
    parts = rel.split("/")
    if parts[0] == ".config" and len(parts) >= 2:
        changed_top.add(parts[1])
    else:
        changed_top.add(parts[0])

def collect_sources():
    items = []
    cfg_root = os.path.join(root, ".config")
    if os.path.isdir(cfg_root):
        for dirpath, dirnames, filenames in os.walk(cfg_root):
            dirnames[:] = sorted(d for d in dirnames if d != "__pycache__")
            for fn in sorted(filenames):
                full = os.path.join(dirpath, fn)
                rel = os.path.relpath(full, root).replace(os.sep, "/")
                if not is_excluded(rel):
                    items.append((rel, full))
    zshrc = os.path.join(root, ".zshrc")
    if os.path.exists(zshrc) or os.path.islink(zshrc):
        items.append((".zshrc", zshrc))
    return items

for rel, src in collect_sources():
    dest = os.path.join(home, rel)

    if is_preserve_only(rel):
        if not os.path.lexists(dest):
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            shutil.copy2(src, dest, follow_symlinks=False)
            print(f"    added: ~/{rel}", file=sys.stderr)
            record_change(rel)
        continue

    if rel in MATUGEN_OUTPUTS:
        if not os.path.lexists(dest):
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            shutil.copy2(src, dest, follow_symlinks=False)
            print(f"    added: ~/{rel}", file=sys.stderr)
            record_change(rel)
        continue

    if os.path.islink(src):
        link_target = os.readlink(src)
        repo_sha = sha_bytes(("SYMLINK:" + link_target).encode("utf-8"))
        rendered_target = link_target.replace("/home/zek", home)
        dest_sha = sha_bytes(("SYMLINK:" + rendered_target).encode("utf-8"))
        if os.path.islink(dest) and os.readlink(dest) == rendered_target:
            new_files[rel] = {"repo_sha": repo_sha, "dest_sha": dest_sha}
            continue
        prev = prev_files.get(rel)
        if os.path.lexists(dest) and prev and prev.get("repo_sha") == repo_sha and not force:
            print(f"    kept local edit: ~/{rel}", file=sys.stderr)
            new_files[rel] = prev
            continue
        if os.path.lexists(dest):
            backup_existing(rel)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        os.symlink(rendered_target, dest)
        new_files[rel] = {"repo_sha": repo_sha, "dest_sha": dest_sha}
        print(f"    updated symlink: ~/{rel}", file=sys.stderr)
        record_change(rel)
        continue

    with open(src, "rb") as f:
        raw = f.read()
    src_mode = stat.S_IMODE(os.stat(src).st_mode)
    repo_sha = sha_bytes(raw)
    rendered = render_content(raw)
    rendered_sha = sha_bytes(rendered)

    if not os.path.lexists(dest):
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "wb") as f:
            f.write(rendered)
        os.chmod(dest, src_mode)
        new_files[rel] = {"repo_sha": repo_sha, "dest_sha": rendered_sha}
        print(f"    added: ~/{rel}", file=sys.stderr)
        record_change(rel)
        continue

    if os.path.islink(dest) or os.path.isdir(dest):
        prev = prev_files.get(rel)
        if prev and prev.get("repo_sha") == repo_sha and not force:
            print(f"    kept local edit: ~/{rel}", file=sys.stderr)
            new_files[rel] = prev
            continue
        backup_existing(rel)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "wb") as f:
            f.write(rendered)
        os.chmod(dest, src_mode)
        new_files[rel] = {"repo_sha": repo_sha, "dest_sha": rendered_sha}
        print(f"    updated: ~/{rel}", file=sys.stderr)
        record_change(rel)
        continue

    cur_dest_sha = sha_file(dest)
    cur_mode = stat.S_IMODE(os.stat(dest).st_mode)
    src_exec = bool(src_mode & 0o111)
    dest_exec = bool(cur_mode & 0o111)

    if cur_dest_sha == rendered_sha and src_exec == dest_exec:
        new_files[rel] = {"repo_sha": repo_sha, "dest_sha": rendered_sha}
        continue

    if cur_dest_sha == rendered_sha and src_exec != dest_exec:
        os.chmod(dest, src_mode)
        new_files[rel] = {"repo_sha": repo_sha, "dest_sha": rendered_sha}
        print(f"    updated permissions: ~/{rel}", file=sys.stderr)
        record_change(rel)
        continue

    prev = prev_files.get(rel)
    if prev and prev.get("repo_sha") == repo_sha and not force:
        print(f"    kept local edit: ~/{rel}", file=sys.stderr)
        new_files[rel] = prev
        continue

    backup_existing(rel)
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with open(dest, "wb") as f:
        f.write(rendered)
    os.chmod(dest, src_mode)
    new_files[rel] = {"repo_sha": repo_sha, "dest_sha": rendered_sha}
    print(f"    updated: ~/{rel}", file=sys.stderr)
    record_change(rel)

for rel, meta in prev_files.items():
    if rel in new_files or is_preserve_only(rel) or rel in MATUGEN_OUTPUTS or is_excluded(rel):
        continue
    dest = os.path.join(home, rel)
    if os.path.lexists(dest):
        backup_existing(rel)
        print(f"    removed (backed up): ~/{rel}", file=sys.stderr)
        record_change(rel)

os.makedirs(os.path.dirname(state_file), exist_ok=True)
with open(state_file, "w", encoding="utf-8") as f:
    json.dump({"files": new_files}, f, indent=2, sort_keys=True)

print("CHANGED_TOP=" + ",".join(sorted(changed_top)))
print("CHANGED_PATHS=" + ",".join(sorted(changed_paths)))
print("BACKUP_USED=" + ("1" if backup_used else "0"))
PY
)"

	CHANGED_TOP=""
	CHANGED_PATHS=""
	BACKUP_USED=0
	while IFS= read -r line; do
		case "$line" in
			CHANGED_TOP=*) CHANGED_TOP="${line#CHANGED_TOP=}" ;;
			CHANGED_PATHS=*) CHANGED_PATHS="${line#CHANGED_PATHS=}" ;;
			BACKUP_USED=*) BACKUP_USED="${line#BACKUP_USED=}" ;;
		esac
	done <<<"$sync_report"

	shopt -s nullglob
	local -a exec_targets=(
		"$HOME/.config/hypr/scripts/"*.sh
		"$HOME/.config/wofi/"*.sh
	)
	local t
	for t in dynamic expand notif start_dyn; do
		[[ -f "$HOME/.config/hypr/scripts/tools/$t" ]] && exec_targets+=("$HOME/.config/hypr/scripts/tools/$t")
	done
	if (( ${#exec_targets[@]} )); then
		chmod +x "${exec_targets[@]}"
	fi
	shopt -u nullglob

	if [[ ",$CHANGED_TOP," == *",hypr,"* ]]; then
		rm -rf "$HOME/.config/hypr/scripts/tools/__pycache__"
	fi

	if [[ ! -f "$HOME/.config/hypr/components/monitors.lua" ]]; then
		echo "    Generating monitors.lua..."
		generate_monitors
	fi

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

	if [[ -z "$CHANGED_TOP" ]]; then
		echo "    Dotfiles are already up to date."
	fi
}

sync_wallpapers() {
	if [[ ! -d "$ROOT/Pictures/wallpapers" ]]; then
		return 0
	fi
	local before after
	before="$(ls -1A "$HOME/Pictures/wallpapers" 2>/dev/null | wc -l)"
	cp -a --update=none "$ROOT/Pictures/wallpapers/." "$HOME/Pictures/wallpapers/"
	after="$(ls -1A "$HOME/Pictures/wallpapers" 2>/dev/null | wc -l)"
	if (( after > before )); then
		echo "==> Added $(( after - before )) new wallpaper(s) to ~/Pictures/wallpapers/"
	fi
}

sync_sddm() {
	[[ -d "$ROOT/usr/share/sddm/themes/WhiteSur" ]] || return 0
	local need_sddm=0
	if [[ ! -d /usr/share/sddm/themes/WhiteSur ]]; then
		need_sddm=1
	elif ! diff -rq -x 'blurred_wallpaper.jpg' "$ROOT/usr/share/sddm/themes/WhiteSur" /usr/share/sddm/themes/WhiteSur >/dev/null 2>&1; then
		need_sddm=1
	elif [[ ! -f /etc/sddm.conf.d/theme.conf ]] || ! grep -q '^Current=WhiteSur$' /etc/sddm.conf.d/theme.conf 2>/dev/null; then
		need_sddm=1
	fi

	if (( need_sddm )); then
		echo "==> Updating SDDM WhiteSur theme..."
		ensure_sudo
		local keep_blur=""
		if [[ -f /usr/share/sddm/themes/WhiteSur/blurred_wallpaper.jpg ]]; then
			TMP_DIR="${TMP_DIR:-$(mktemp -d)}"
			cp -a /usr/share/sddm/themes/WhiteSur/blurred_wallpaper.jpg "$TMP_DIR/blurred_wallpaper.jpg"
			keep_blur="$TMP_DIR/blurred_wallpaper.jpg"
		fi
		sudo mkdir -p /usr/share/sddm/themes/WhiteSur /etc/sddm.conf.d
		sudo cp -a "$ROOT/usr/share/sddm/themes/WhiteSur/." /usr/share/sddm/themes/WhiteSur/
		if [[ -n "$keep_blur" ]]; then
			sudo cp -a "$keep_blur" /usr/share/sddm/themes/WhiteSur/blurred_wallpaper.jpg
		fi
		sudo chown -R "$ME:$ME" /usr/share/sddm/themes/WhiteSur
		printf '[Theme]\nCurrent=WhiteSur\n' | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null
	fi
}

sync_plugins_and_nvim() {
	NEED_HYPRPM_RELOAD=0
	if command -v hyprpm >/dev/null 2>&1; then
		local hyprpm_out
		hyprpm_out="$(hyprpm list 2>/dev/null | sed -r 's/\x1B\[[0-9;]*[mK]//g' || true)"
		if (( FORCE_PLUGINS )) || ! grep -q "Plugin hyprglass" <<<"$hyprpm_out" || ! grep -q "Plugin scrolloverview" <<<"$hyprpm_out"; then
			echo "==> Updating hyprpm plugins..."
			ensure_sudo
			hyprpm update
			if ! grep -q "Plugin hyprglass" <<<"$hyprpm_out"; then
				{ yes || true; } | hyprpm add https://github.com/hyprnux/hyprglass
			fi
			if ! grep -q "Plugin scrolloverview" <<<"$hyprpm_out"; then
				{ yes || true; } | hyprpm add https://github.com/yayuuu/hyprland-scroll-overview.git
			fi
			NEED_HYPRPM_RELOAD=1
			hyprpm_out="$(hyprpm list 2>/dev/null | sed -r 's/\x1B\[[0-9;]*[mK]//g' || true)"
		fi
		if ! grep -A1 "Plugin hyprglass" <<<"$hyprpm_out" | grep -q "enabled: true"; then
			ensure_sudo
			hyprpm enable hyprglass >/dev/null 2>&1 || true
			NEED_HYPRPM_RELOAD=1
		fi
		if ! grep -A1 "Plugin scrolloverview" <<<"$hyprpm_out" | grep -q "enabled: true"; then
			ensure_sudo
			hyprpm enable scrolloverview >/dev/null 2>&1 || true
			NEED_HYPRPM_RELOAD=1
		fi
	fi

	if command -v nvim >/dev/null 2>&1; then
		if [[ ! -d "$HOME/.local/share/nvim/lazy/lazy.nvim" ]] || [[ ",$CHANGED_PATHS," == *",.config/nvim/lazy-lock.json,"* ]] || [[ ",$CHANGED_PATHS," == *",.config/nvim/lua/plugins/"* ]]; then
			echo "==> Syncing Neovim plugins..."
			nvim --headless "+Lazy! restore" +qa || true
		fi
	fi
}

regen_matugen_if_needed() {
	MATUGEN_REGEN=0
	if [[ ",$CHANGED_TOP," != *",matugen,"* ]]; then
		return 0
	fi

	local wall="" preview="" ext="" thumb=""
	if [[ -f "$HOME/.cache/current_wall_state" ]]; then
		wall="$(<"$HOME/.cache/current_wall_state")"
	elif [[ -f "$HOME/.config/waypaper/config.ini" ]]; then
		wall="$(grep '^wallpaper =' "$HOME/.config/waypaper/config.ini" 2>/dev/null | cut -d '=' -f2 | xargs || true)"
		wall="${wall/#\~/$HOME}"
	fi

	if [[ -n "$wall" && -f "$wall" ]] && command -v matugen >/dev/null 2>&1; then
		ext="${wall##*.}"
		if [[ "${ext,,}" =~ ^(mp4|webm|mkv|gif)$ ]]; then
			thumb="$HOME/.cache/matugen_thumbs/thumb_$(basename "$wall").jpg"
			if [[ ! -f "$thumb" ]] && command -v ffmpeg >/dev/null 2>&1; then
				mkdir -p "$HOME/.cache/matugen_thumbs"
				ffmpeg -y -i "$wall" -ss 00:00:01.000 -vframes 1 "$thumb" -loglevel quiet || true
			fi
			preview="$thumb"
		else
			preview="$wall"
		fi

		if [[ -n "$preview" && -f "$preview" ]]; then
			echo "==> Regenerating matugen colors for $(basename "$wall")..."
			if matugen image -t scheme-smart -m smart --source-color-index 0 "$preview" >/dev/null 2>&1; then
				MATUGEN_REGEN=1
				return 0
			fi
		fi
	fi

	# Fallback if no active wallpaper is configured yet: sync color files from repo
	local f
	for f in \
		.config/hypr/colors.lua \
		.config/hypr/colors-wallust.conf \
		.config/kitty/colors.conf \
		.config/rofi/colors.rasi \
		.config/swaync/colors.css \
		.config/waybar/colors.css \
		.config/wlogout/colors.css
	do
		if [[ -f "$ROOT/$f" ]] && ! cmp -s "$ROOT/$f" "$HOME/$f"; then
			cp -a "$ROOT/$f" "$HOME/$f"
			MATUGEN_REGEN=1
		fi
	done
}

reload_session() {
	[[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] || return 0

	if (( NEED_HYPRPM_RELOAD )); then
		hyprpm reload >/dev/null 2>&1 || true
	fi

	if (( NEED_HYPRPM_RELOAD || MATUGEN_REGEN )) || [[ ",$CHANGED_TOP," == *",hypr,"* ]]; then
		echo "==> Reloading Hyprland..."
		hyprctl reload >/dev/null 2>&1 || true
	fi

	if [[ ",$CHANGED_PATHS," == *",.config/hypr/components/autostart.lua,"* ]] && command -v cliphist >/dev/null 2>&1 && command -v wl-paste >/dev/null 2>&1; then
		pgrep -f "wl-paste --type text --watch cliphist store" >/dev/null 2>&1 || setsid -f wl-paste --type text --watch cliphist store >/dev/null 2>&1
		pgrep -f "wl-paste --type image --watch cliphist store" >/dev/null 2>&1 || setsid -f wl-paste --type image --watch cliphist store >/dev/null 2>&1
	fi

	if [[ ",$CHANGED_PATHS," == *",.config/hypr/scripts/tools/start_dyn,"* ]] || [[ ",$CHANGED_PATHS," == *",.config/hypr/scripts/tools/dynamic,"* ]]; then
		if pgrep -f "$HOME/.config/hypr/scripts/tools/start_dyn" >/dev/null 2>&1; then
			pkill -f "$HOME/.config/hypr/scripts/tools/dynamic" >/dev/null 2>&1 || true
			pkill -f "$HOME/.config/hypr/scripts/tools/start_dyn" >/dev/null 2>&1 || true
			setsid -f bash "$HOME/.config/hypr/scripts/tools/start_dyn" >/dev/null 2>&1
		fi
	fi

	if (( MATUGEN_REGEN )) || [[ ",$CHANGED_TOP," == *",waybar,"* ]]; then
		if [[ ",$CHANGED_PATHS," == *",.config/waybar/config,"* ]] && pgrep -x waybar >/dev/null 2>&1; then
			pkill -x waybar >/dev/null 2>&1 || true
			setsid -f waybar >/dev/null 2>&1
		elif pgrep -x waybar >/dev/null 2>&1; then
			killall -SIGUSR2 waybar 2>/dev/null || true
		fi
	fi

	if (( MATUGEN_REGEN )) || [[ ",$CHANGED_TOP," == *",swaync,"* ]]; then
		if [[ ",$CHANGED_PATHS," == *",.config/swaync/config.json,"* ]] && pgrep -x swaync >/dev/null 2>&1; then
			pkill -x swaync >/dev/null 2>&1 || true
			setsid -f swaync >/dev/null 2>&1
		elif pgrep -x swaync >/dev/null 2>&1; then
			swaync-client -rs >/dev/null 2>&1 || true
		fi
	fi

	if (( MATUGEN_REGEN )) || [[ ",$CHANGED_TOP," == *",kitty,"* ]]; then
		pkill -USR1 kitty 2>/dev/null || true
	fi
}

if (( ! NO_PULL )); then
	pull_repo
fi

if (( ! NO_PKGS )); then
	sync_packages
fi

sync_configs
sync_wallpapers
sync_sddm
sync_plugins_and_nvim
regen_matugen_if_needed
reload_session

if (( BACKUP_USED )) && [[ -d "$BACKUP" ]]; then
	echo "backup: $BACKUP"
fi
echo "==> Done."
