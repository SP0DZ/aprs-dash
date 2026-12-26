# APRS Dash

**Dashboard dla stacji APRS z Dire Wolfem — jeden program w Go, bez serwera WWW, PHP i npm.**
_Dashboard for an APRS station running Dire Wolf — a single Go program, no web server, PHP or npm._

![Radar](docs/radar.png)

## Co to jest / What it is

**PL:** Radar pokazuje na mapie stacje, które słyszy Twój digipeater lub iGate, ze śladami ruchu. Kolor mówi, czy stację słychać wprost, przez digi czy z internetu. Są też lista stacji, surowe pakiety na żywo oraz stan: ruch w godzinach, kogo słychać bezpośrednio, kto powtarza Twój bikon i czy dźwięk z radia nie jest za głośny. Na górze każdego ekranu jest ostatnia odebrana ramka z kompasem. W Ustawieniach, po podaniu hasła, zmienisz znak, położenie, poziomy audio (mikser ALSA) i moduł radiowy SA818. Działa na telefonie i dużym ekranie. Cztery języki: polski, angielski, niemiecki, szwedzki.

**EN:** The radar maps the stations your digipeater or iGate hears, with their tracks. The colour tells whether a station is heard directly, via a digi or from the internet. There is also a station list, live raw packets and a status screen: traffic per hour, who is heard directly, who repeats your beacon and whether the radio audio is too loud. The last received frame, with a compass, is on top of every screen. In Settings, behind a password, you can change the callsign, position, audio levels (ALSA mixer) and the SA818 radio module. Works on a phone and on a large screen. Four languages: Polish, English, German, Swedish.

| Stacje / Stations | Stan / Status |
|---|---|
| ![Stacje](docs/stations.png) | ![Stan](docs/state.png) |

| Pakiety / Packets | Telefon / Phone |
|---|---|
| ![Pakiety](docs/packets.png) | <img src="docs/phone.png" width="260" alt="Telefon"> |

| Audio | SA818 |
|---|---|
| ![Audio](docs/set-audio.png) | ![SA818](docs/set-sa818.png) |

_Zrzuty pochodzą z trybu demo, znaki są zmyślone. / Screenshots come from the demo mode, the callsigns are made up._

## Wymagania / Requirements

- Linux (arm64, armv6/armv7, amd64), `systemd`, `curl`. / Linux (arm64, armv6/armv7, amd64), `systemd`, `curl`.
- [Dire Wolf](https://github.com/wb2osz/direwolf) jako usługa systemd (`direwolf.service`): dashboard czyta jej dziennik. / running as a systemd service (`direwolf.service`): the dashboard reads its journal.
- Podkład mapy obejmuje na razie Polskę i okolice. Gdzie indziej radar działa, ale bez mapy pod spodem. / The background map currently covers Poland and its surroundings. Elsewhere the radar works without it.

## Instalacja / Install

```sh
curl -fsSLO https://github.com/SP0DZ/aprs-dash/releases/latest/download/install.sh
less install.sh          # przejrzyj zanim uruchomisz / review before running
sudo sh install.sh
```

Inny port / a different port: `sudo APRS_PORT=8080 sh install.sh`

**PL:** Instalator rozpoznaje procesor, sprawdza sumy SHA-256 i nie nadpisuje istniejącego `config.toml`. Na końcu wypisuje wylosowane hasło do Ustawień. Znak i położenie stacji program bierze z jej własnego bikonu (`PBEACON`), a możesz je też wpisać w Ustawieniach.

**EN:** The installer detects the CPU, verifies the SHA-256 sums and never overwrites an existing `config.toml`. At the end it prints a random password for Settings. The callsign and position are taken from the station's own beacon (`PBEACON`); you can also set them in Settings.

**PL:** Podgląd widzi każdy, kto otworzy stronę. Ustawienia wymagają hasła i domyślnie działają tylko z sieci lokalnej (oraz przez Tailscale). Program nie steruje Dire Wolfem i działa jako osobny użytkownik bez praw roota. Strona używa HTTP bez szyfrowania. Zakładka SA818 pojawia się, gdy istnieje `/opt/sa818/sa818.json` albo port jest wpisany w `config.toml` (sekcja `radio`). Do miksera potrzebny jest pakiet `alsa-utils`.

**EN:** Anyone who opens the page can view it. Settings need a password and by default work only from the local network (and over Tailscale). The program does not control Dire Wolf and runs as its own user without root rights. The page uses plain HTTP. The SA818 tab appears when `/opt/sa818/sa818.json` exists or the port is set in `config.toml` (`radio` section). The mixer needs the `alsa-utils` package.

## Klawisze / Keys

`R` `S` `P` `I` `U` `O` ekrany / screens · `↑` `↓` zasięg / range · `←` `→` okres / period

## Aktualizacja i odinstalowanie / Update and uninstall

```sh
sudo sh install.sh            # aktualizuje, zachowuje config.toml / updates, keeps config.toml
sudo sh install.sh uninstall  # usuwa program; pyta o ustawienia i dane / removes the program; asks about settings and data
```

## Demo

- **Windows:** pobierz `aprs-dash-windows-amd64.exe` z [wydań](https://github.com/SP0DZ/aprs-dash/releases/latest) i uruchom. Służy tylko do podglądu. / download it from the releases and run it. Demo only.
- **Linux:** `./aprs-dash-linux-amd64 -demo`

Otwórz / open `http://localhost:8080`. Dane są zmyślone / the data is made up.

## Licencja / License

Program darmowy do użytku na własnej stacji; bez rozpowszechniania i przeróbek. Zobacz [LICENSE](LICENSE).
Free to use on your own station; no redistribution or modification. See [LICENSE](LICENSE).

---

Autor / author: SP0DZ, **[FM Poland](https://fm-poland.pl)**
