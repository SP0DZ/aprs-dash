# APRS Dash

**Dashboard dla stacji APRS z Dire Wolfem — jeden program w Go, bez serwera WWW, PHP i npm.**
_Dashboard for an APRS station running Dire Wolf — a single Go program, no web server, PHP or npm._

![Radar](docs/radar.png)

**Instrukcja ze zrzutami / Manual with screenshots:** [wiki](https://github.com/SP0DZ/aprs-dash/wiki) (PL · EN · DE · SV)

## Co to jest / What it is

**PL:** Radar pokazuje na mapie stacje, które słyszy Twój digipeater lub iGate, ze śladami ruchu i drogą ostatniego pakietu.

- **Trzy mapy:** sam zarys, własna mapa dróg zapisana na stacji (działa bez internetu) i OpenStreetMap. Zoom od 500 m do 400 km, śledzenie wybranej stacji.
- **Pogoda na mapie:** temperatura, wiatr, ciśnienie i wilgotność ze stacji APRS, jako liczby i kolory. Odczyty zepsutych czujników program pomija sam, a możesz też wyłączyć pojedynczy czujnik ręcznie.
- **Własne obiekty:** klikasz miejsce na mapie i nadajesz obiekt przez radio lub APRS-IS, z planem, edycją i odwołaniem.
- **Wiadomości:** pisanie i odbieranie, z ponawianiem do potwierdzenia.
- **Statystyki:** od doby do roku, zasięg w 16 kierunkach, kogo słychać wprost i kto powtarza Twój bikon.
- **Ustawienia na hasło:** położenie na mapie z celownikiem i przelicznikiem lokatora, mapy na zapas, mikser ALSA, moduł radiowy SA818.
- **Pomoc** na stronie, do wydrukowania. Działa na telefonie i dużym ekranie. Cztery języki: polski, angielski, niemiecki, szwedzki.

**EN:** The radar maps the stations your digipeater or iGate hears, with their tracks and the path of the latest packet.

- **Three maps:** outline only, a road map stored on the station (works offline) and OpenStreetMap. Zoom from 500 m to 400 km; the map can follow a chosen station.
- **Weather on the map:** temperature, wind, pressure and humidity from APRS stations, shown as numbers and colours. Readings of broken sensors are left out automatically, and you can switch off a single sensor by hand.
- **Your own objects:** click a place on the map and send an object by radio or APRS-IS, with a schedule, editing and recall.
- **Messages:** write and receive, repeated until confirmed.
- **Statistics:** from a day to a year, range in 16 directions, who is heard directly and who repeats your beacon.
- **Settings behind a password:** position on a map with a crosshair and locator conversion, maps for offline use, ALSA mixer, SA818 radio module.
- **Help** built in and printable. Works on a phone and on a large screen. Four languages: Polish, English, German, Swedish.

| Mapa OSM / OSM map | Statystyki / Statistics |
|---|---|
| ![Mapa OSM](docs/map-osm.png) | ![Statystyki](docs/state.png) |

| Pogoda / Weather | Wyłączanie czujnika / Switching off a sensor |
|---|---|
| ![Pogoda](docs/weather.png) | ![Czujniki](docs/sensors.png) |

| Własny obiekt / Your own object | Położenie stacji / Station position |
|---|---|
| ![Obiekt](docs/object.png) | ![Położenie](docs/set-place.png) |

| Mapy na zapas / Maps for offline use | Pomoc / Help |
|---|---|
| ![Mapy](docs/set-maps.webp) | ![Pomoc](docs/help-topic.png) |

| Stacje / Stations | Pakiety / Packets |
|---|---|
| ![Stacje](docs/stations.png) | ![Pakiety](docs/packets.png) |

| Audio | SA818 |
|---|---|
| ![Audio](docs/set-audio.png) | ![SA818](docs/set-sa818.png) |

<img src="docs/phone.png" width="260" alt="Telefon / Phone">

_Zrzuty pochodzą z trybu demo, znaki są zmyślone. Mapy: © OpenStreetMap. / Screenshots come from the demo mode, the callsigns are made up. Maps: © OpenStreetMap._

## Wymagania / Requirements

- Linux (arm64, armv6/armv7, amd64), `systemd`, `curl`. / Linux (arm64, armv6/armv7, amd64), `systemd`, `curl`.
- [Dire Wolf](https://github.com/wb2osz/direwolf) jako usługa systemd (`direwolf.service`): dashboard czyta jej dziennik. / running as a systemd service (`direwolf.service`): the dashboard reads its journal.
- Obiekty i wiadomości przez radio wymagają `KISSPORT 8001` w `direwolf.conf`. / Objects and messages by radio need `KISSPORT 8001` in `direwolf.conf`.
- Mapa RADAR (sam zarys) obejmuje Polskę i okolice; mapy DROGI i OSM działają wszędzie. / The RADAR map (outline only) covers Poland and its surroundings; the ROADS and OSM maps work everywhere.

## Instalacja / Install

```sh
curl -fsSLO https://github.com/SP0DZ/aprs-dash/releases/latest/download/install.sh
less install.sh          # przejrzyj zanim uruchomisz / review before running
sudo sh install.sh
```

Inny port / a different port: `sudo APRS_PORT=8080 sh install.sh`

**PL:** Instalator rozpoznaje procesor, sprawdza sumy SHA-256 i nie nadpisuje istniejącego `config.toml`. Na końcu wypisuje wylosowane hasło do Ustawień. Znak i położenie stacji program bierze z jej własnego bikonu (`PBEACON`), a możesz je też wpisać w Ustawieniach.

**EN:** The installer detects the CPU, verifies the SHA-256 sums and never overwrites an existing `config.toml`. At the end it prints a random password for Settings. The callsign and position are taken from the station's own beacon (`PBEACON`); you can also set them in Settings.

**PL:** Podgląd widzi każdy, kto otworzy stronę. Ustawienia wymagają hasła i domyślnie działają tylko z sieci lokalnej (oraz przez Tailscale). Bez logowania adres stacji otwiera podgląd (`/public`). Aby się zalogować, dopisz do adresu `/login`; tę nazwę możesz zmienić w Ustawieniach. Program nie zmienia ustawień Dire Wolfa; nadaje tylko obiekty i wiadomości, które wyślesz. Działa jako osobny użytkownik bez praw roota. Strona używa HTTP bez szyfrowania. Zakładka SA818 pojawia się, gdy istnieje `/opt/sa818/sa818.json` albo port jest wpisany w `config.toml` (sekcja `radio`). Do miksera potrzebny jest pakiet `alsa-utils`.

**EN:** Anyone who opens the page can view it. Settings need a password and by default work only from the local network (and over Tailscale). Without signing in, the station address opens the view (`/public`). To sign in, add `/login` to the address; you can change this name in Settings. The program does not change the Dire Wolf configuration; it transmits only the objects and messages you send. It runs as its own user without root rights. The page uses plain HTTP. The SA818 tab appears when `/opt/sa818/sa818.json` exists or the port is set in `config.toml` (`radio` section). The mixer needs the `alsa-utils` package.

## Klawisze / Keys

`R` radar · `N` stacje / stations · `P` pakiety / packets · `S` statystyki / statistics · `U` ustawienia / settings · `H` pomoc / help · `O` credits · `+` `-` zoom · `←` `→` okres / period · `M` mapa / map · `W` pogoda / weather · `C` powrót do stacji / back to the station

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
