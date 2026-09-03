# Desert Rhythm for Omarchy

A live weather widget and detail panel designed as an optional companion to the
[Santa Fe theme](https://github.com/majesticio/omarchy-santa-fe-theme).

The bar shows current conditions, temperature, and a phase calculated from the
day's real sunrise and sunset:

- Blue hour and desert dawn
- High desert day
- Golden hour
- Adobe afterglow and desert night

## Actions

| Input | Action |
| --- | --- |
| Left click | Open the Desert Rhythm weather panel |
| Middle click | Refresh conditions |
| Right click | Toggle Omarchy night light |

The Santa Fe-styled panel includes current conditions, feels-like temperature,
wind, humidity, and a three-day forecast. A live horizon carries the sun from
today's actual sunrise to sunset, then becomes a star field with the moon's
phase, illumination, moonrise, and moonset. Weather and astronomy data are
fetched directly from wttr.in and refreshed every 15 minutes.

## Install

Review the source, then install and enable it:

```bash
omarchy plugin add https://github.com/majesticio/omarchy-desert-rhythm-plugin --enable
```

Omarchy places it in the center section by default. Move it whenever you like:

```bash
omarchy bar move io.github.majesticio.desert-weather --section center --after omarchy.weather
```

## Remove

```bash
omarchy plugin remove io.github.majesticio.desert-weather
```

## Security

Omarchy shell plugins run as user code inside the long-lived shell process.
This plugin contains three QML files. It fetches weather data from wttr.in and
only invokes Omarchy's night-light command for the documented right-click action.

## Dependencies

- Omarchy's Quattro shell plugin runtime
- `curl` at `/usr/bin/curl`, used for read-only HTTPS requests to `wttr.in`
- Network access to `https://wttr.in`

The plugin has no installer hooks, background service, package installation, or
privileged commands.

Weather responses are limited to 200,000 bytes and ten seconds before they reach
the shell. All response-derived labels are rendered as plain text, and any
in-flight fetch is stopped when the plugin is unloaded.

## License

MIT. See [LICENSE](LICENSE).
