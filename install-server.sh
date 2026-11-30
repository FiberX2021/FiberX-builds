#!/usr/bin/env bash
# FiberX server: the one command. Public (it holds no code and no secrets); it asks once for a read-only
# GitHub key, fetches the private code to /opt/fiberx/src and runs its installer.
#   curl -fsSL https://raw.githubusercontent.com/FiberX2021/FiberX-builds/main/install-server.sh | sudo bash
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Пуснете с sudo."; exit 1; }
BASE=/opt/fiberx
REPO=github.com/FiberX2021/fiberx.git
mkdir -p "$BASE"; chmod 700 "$BASE"
command -v git >/dev/null || { apt-get update -q && apt-get install -y -q git; }
if [ ! -s "$BASE/github-token" ]; then
  echo "Нужен е ключ за GitHub само за четене (вижте ръководството, стъпка „Ключ за GitHub“)."
  read -r -s -p "Ключ (не се показва, докато пишете): " t </dev/tty; echo
  umask 077; printf '%s' "$t" > "$BASE/github-token"; umask 022
fi
T=$(cat "$BASE/github-token")
if [ -d "$BASE/src/.git" ]; then
  git -C "$BASE/src" pull -q "https://x-access-token:$T@$REPO" main
else
  git clone -q --depth 50 "https://x-access-token:$T@$REPO" "$BASE/src" || {
    rm -f "$BASE/github-token"; echo "Кодът не се изтегли: проверете ключа и пуснете командата пак."; exit 1; }
  git -C "$BASE/src" remote set-url origin "https://$REPO"     # the key is not kept in the git settings
fi
exec bash "$BASE/src/server/deploy/install.sh"
