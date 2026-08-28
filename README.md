# Desert Rhythm for Omarchy

A live weather widget and detail panel designed as an optional companion to the
[Santa Fe theme](https://github.com/majesticio/omarchy-santa-fe-theme).

The bar shows current conditions, temperature, and one of four local-clock phases:

- Dawn
- High desert day
- Golden hour
- Desert night

## Actions

| Input | Action |
| --- | --- |
| Left click | Open the Desert Rhythm weather panel |
| Middle click | Refresh conditions |
| Right click | Toggle Omarchy night light |

The Santa Fe-styled panel includes current conditions, feels-like temperature,
wind, humidity, sunrise and sunset, and a three-day forecast. Weather data is
fetched directly from wttr.in and refreshed every 15 minutes.

## Install

Review the source, then install and enable it:

```bash
omarchy plugin add https://github.com/majesticio/omarchy-desert-rhythm-plugin --enable --yes
```

Omarchy places it in the center section by default. Move it whenever you like:

```bash
omarchy bar move majesticio.desert-weather --section center --after omarchy.weather
```

## Remove

```bash
omarchy plugin remove majesticio.desert-weather
```

## Security

Omarchy shell plugins run as user code inside the long-lived shell process.
This plugin contains two QML files. It fetches weather data from wttr.in and
only invokes Omarchy's night-light command for the documented right-click action.

## License

MIT. See [LICENSE](LICENSE).
