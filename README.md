# ListenBrainz Now Playing for KDE Plasma 6

A small Plasma 6 widget that shows what you are currently listening to on
ListenBrainz, no matter which computer or music player submitted it.

## Features

- Shows the current track, artist, release and cover art
- Refreshes every 30 seconds using the public ListenBrainz API
- Hides itself (becomes fully transparent) when nothing is playing
- Clicking the widget opens your ListenBrainz profile
- No password or API token is needed — only your public ListenBrainz username

## Installation

### From a release (recommended)

Download `listenbrainz-widget-1.0.0.plasmoid` from the
[Releases](https://github.com/Trez-zerT/listenbrainz-widget/releases) page,
then install it:

```sh
kpackagetool6 --type Plasma/Applet --install ~/Downloads/listenbrainz-widget-1.0.0.plasmoid
```

To update an existing installation, use `--upgrade` instead of `--install`.

If the widget does not appear in the **Add Widgets** dialog immediately, log
out and back in to restart Plasma.

### From source

```sh
git clone https://github.com/Trez-zerT/listenbrainz-widget.git
cd listenbrainz-widget
kpackagetool6 --type Plasma/Applet --install .
```

To reinstall after making changes:

```sh
kpackagetool6 --type Plasma/Applet --upgrade .
```

### Uninstall

```sh
kpackagetool6 --type Plasma/Applet --remove org.thomas.listenbrainz
```

## Configuration

1. Add **ListenBrainz Now Playing** to your desktop or panel.
2. Right-click it and choose **Configure** → **General**.
3. Enter your ListenBrainz username — the part after
   `listenbrainz.org/user/` in your profile URL.

While no username is configured, clicking the widget opens the configuration
dialog.

The widget stays visible for setup and error messages. Once it has a valid
username and is idle, its opacity goes to zero; right-click the invisible area
or wait for playback to start to interact with it again.

## How it works

The widget polls:

```text
https://api.listenbrainz.org/1/user/<username>/playing-now
```

It uses the same ListenBrainz data as the official embeddable
[Playing Now widget](https://listenbrainz.readthedocs.io/en/latest/users/widgets.html),
but renders it natively in QML instead of embedding a web page. Cover art comes
from the `mbid_mapping` cover-art fields in the listen metadata (with a
Cover Art Archive fallback when a release MBID is available).

## Building a package

```sh
./package.sh
```

This creates `build/listenbrainz-widget-<version>.plasmoid`, suitable for
uploading to a GitHub release or the KDE Store.

## Requirements

- KDE Plasma 6
- KDE Frameworks 6 and Kirigami

## License

GPL-2.0-or-later. See [LICENSE](LICENSE).
