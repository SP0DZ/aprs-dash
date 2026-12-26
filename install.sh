#!/bin/sh
# Instalator APRS Dash (https://github.com/SP0DZ/aprs-dash).
#   sudo sh install.sh            # instalacja albo aktualizacja
#   sudo sh install.sh uninstall  # odinstalowanie
# Zmienne: APRS_PORT (domyslnie 80), APRS_VERSION (domyslnie latest).
set -eu

REPO="SP0DZ/aprs-dash"
BIN="/usr/local/bin/aprs-dash"
CFGDIR="/etc/aprs-dash"
UNIT="/etc/systemd/system/aprs-dash.service"
PORT="${APRS_PORT:-80}"
VER="${APRS_VERSION:-latest}"
CMD="${1:-install}"

say() { printf '%s\n' "$*"; }
die() { printf 'BLAD: %s\n' "$*" >&2; exit 1; }
ask() { # tak/nie, domyslnie nie; bez terminala zwraca nie
  [ -t 0 ] || return 1
  printf '%s [t/N] ' "$1"; read -r a || return 1
  case "$a" in [tTyY]*) return 0 ;; *) return 1 ;; esac
}

[ "$(id -u)" = 0 ] || die "uruchom jako root: sudo sh install.sh"
case "$PORT" in ''|*[!0-9]*) die "APRS_PORT musi byc liczba" ;; esac

if [ "$CMD" = uninstall ]; then
  systemctl disable --now aprs-dash 2>/dev/null || true
  rm -f "$BIN" "$UNIT"
  systemctl daemon-reload 2>/dev/null || true
  say "Usunieto program i usluge."
  if ask "Usunac takze ustawienia i zebrane dane ($CFGDIR, /var/lib/aprs-dash)?"; then
    rm -rf "$CFGDIR" /var/lib/aprs-dash /var/lib/private/aprs-dash; userdel aprs-dash 2>/dev/null || true; say "Usunieto."
  else say "Zostawiono $CFGDIR i /var/lib/aprs-dash."; fi
  exit 0
fi
[ "$CMD" = install ] || die "nieznane polecenie: $CMD (install albo uninstall)"

for c in curl sha256sum systemctl journalctl; do command -v "$c" >/dev/null || die "potrzebny jest $c"; done

if [ "$VER" = latest ]; then U="https://github.com/$REPO/releases/latest/download"
else U="https://github.com/$REPO/releases/download/$VER"; fi
fetch() { curl -fsSL "$U/$1" -o "$tmp/$1" || die "nie udalo sie pobrac: $U/$1"; }

case "$(uname -m)" in
  aarch64|arm64) A=linux-arm64 ;;
  armv6l|armv7l|arm) A=linux-armv6 ;;
  x86_64|amd64) A=linux-amd64 ;;
  *) die "nieznany procesor: $(uname -m)" ;;
esac

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
say "Pobieram wersje $VER dla $A ..."
fetch SHA256SUMS
for f in "aprs-dash-$A" aprs-dash.service config.example.toml; do
  fetch "$f"
  want="$(awk -v f="$f" '$2=="*"f||$2==f{print $1}' "$tmp/SHA256SUMS")"
  [ -n "$want" ] || die "brak sumy dla $f w SHA256SUMS"
  [ "$(sha256sum "$tmp/$f" | awk '{print $1}')" = "$want" ] || die "suma SHA-256 dla $f sie nie zgadza - pobranie odrzucone"
done

if [ -e "$BIN" ] && [ -e "$CFGDIR/config.toml" ]; then
  say "Aktualizacja, ustawienia z $CFGDIR/config.toml zostaja."
else
  if ! systemctl cat direwolf.service >/dev/null 2>&1; then
    say "Uwaga: nie ma uslugi direwolf.service. Dashboard czyta jej dziennik, wiec Direwolf musi dzialac jako usluga systemd."
    say "Gdy Twoja usluga nazywa sie inaczej, wpisz jej nazwe w $CFGDIR/config.toml, pole unit."
  fi
  if command -v ss >/dev/null 2>&1 && ss -ltn 2>/dev/null | grep -q ":$PORT "; then
    say "Uwaga: cos juz nasluchuje na porcie $PORT."
    ask "Instalowac mimo to na porcie $PORT?" || die "Przerwano. Wybierz inny port: sudo APRS_PORT=8080 sh install.sh"
  fi
fi

install -d "$CFGDIR"
FRESH=0
if [ ! -e "$CFGDIR/config.toml" ]; then
  FRESH=1
  sed "s/^listen = \":80\"/listen = \":$PORT\"/" "$tmp/config.example.toml" > "$CFGDIR/config.toml"
fi
# Wlasny uzytkownik bez logowania. Moze zapisac tylko config.toml (ekran Ustawienia) i swoje dane.
# Usluga z wersji 0.1 miala uzytkownika tymczasowego o tej samej nazwie: dopoki dziala, konta nie da sie zalozyc.
systemctl stop aprs-dash 2>/dev/null || true
for g in audio dialout; do getent group "$g" >/dev/null || groupadd --system "$g"; done
grep -q '^aprs-dash:' /etc/passwd || useradd --system --user-group --no-create-home --home-dir /nonexistent --shell /usr/sbin/nologin aprs-dash
# Haslo do Ustawien: gdy nie ma go w pliku, losujemy i pokazujemy na koncu.
PASS=""
if ! grep -Eq '^[[:space:]]*password[[:space:]]*=' "$CFGDIR/config.toml"; then
  grep -Eq '^[[:space:]]*\[control\]' "$CFGDIR/config.toml" || printf '\n[control]\n' >> "$CFGDIR/config.toml"
  PASS=new; sed -i '/^[[:space:]]*\[control\]/a password = ""' "$CFGDIR/config.toml"
elif [ "$FRESH" = 1 ]; then PASS=new; fi
if [ -n "$PASS" ]; then
  PASS="$(tr -dc 'a-hjkmnp-z2-9' < /dev/urandom | head -c 12)"
  sed -i "s/^\([[:space:]]*password[[:space:]]*=[[:space:]]*\)\"\"/\1\"$PASS\"/" "$CFGDIR/config.toml"
fi
chown -R aprs-dash:aprs-dash "$CFGDIR"
chmod 750 "$CFGDIR"; chmod 640 "$CFGDIR/config.toml"
install -m 755 "$tmp/aprs-dash-$A" "$BIN"
install -m 644 "$tmp/aprs-dash.service" "$UNIT"
systemctl daemon-reload
systemctl enable -q aprs-dash
systemctl restart aprs-dash
sleep 3
systemctl is-active --quiet aprs-dash || die "usluga nie wstala. Sprawdz: journalctl -u aprs-dash"

ip="$(hostname -I 2>/dev/null | awk '{print $1}')"; [ -n "$ip" ] || ip="ADRES-STACJI"
port="$(sed -n 's/^listen = ".*:\([0-9]*\)".*/\1/p' "$CFGDIR/config.toml")"
host="http://$ip"; [ "${port:-80}" = 80 ] || host="$host:$port"
say "Gotowe, wersja $("$BIN" -version). Dashboard dziala na: $host"
if [ -n "$PASS" ]; then say "Haslo do ekranu Ustawienia: $PASS (zmienisz je na tym ekranie)"; fi
