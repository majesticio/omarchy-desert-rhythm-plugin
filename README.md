# Desert Rhythm for Omarchy

A small, time-aware desert status widget designed as an optional companion to the
[Santa Fe theme](https://github.com/majesticio/omarchy-santa-fe-theme).

The labeled control follows the local clock through four visual phases:

- Dawn
- High desert day
- Golden hour
- Desert night

## Actions

| Input | Action |
| --- | --- |
| Left click | Open the standard Omarchy weather panel |
| Middle click | Toggle Omarchy night light |
| Right click | Cycle the active theme wallpaper |

## Install

Review the source, then install and enable it:

```bash
omarchy plugin add https://github.com/majesticio/omarchy-desert-rhythm-plugin --enable --yes
```

Omarchy places it in the center section by default. Move it whenever you like:

```bash
omarchy bar move majesticio.desert-rhythm --section center --after omarchy.weather
```

## Remove

```bash
omarchy plugin remove majesticio.desert-rhythm
```

## Security

Omarchy shell plugins run as user code inside the long-lived shell process.
This plugin contains one QML file and only invokes the three documented
Omarchy commands listed above.

## License

MIT. See [LICENSE](LICENSE).
