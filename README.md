# ListenBrainz Now Playing for KDE Plasma 6

A small Plasma 6 widget that shows what you are currently listening to on
ListenBrainz, no matter which computer or music player submitted it.

## Features

- Shows the current track, artist, release and cover art
- Refreshes every 30 seconds using the public ListenBrainz API
- Keeps showing the last known track if the connection to ListenBrainz fails
- Hides itself (becomes fully transparent) when nothing is playing
- Configurable background opacity and font color
- Only your public ListenBrainz username is required; no password is needed
- An optional ListenBrainz token is needed only for album art lookup when your
  player does not submit MusicBrainz IDs; without it, the widget still works
  (as text only if no cover art can be resolved)
- Clicking the widget opens your ListenBrainz profile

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
4. Only your username is required for playback. Optionally enter your
   ListenBrainz user token (from your ListenBrainz settings page) only if you
   want album art lookup when your player does not submit MusicBrainz IDs. The
   token is sent only to the ListenBrainz API.
5. Adjust **Background opacity** (0% transparent to 100% opaque) and enable
   **Use a custom font color** if the default Plasma theme text color is not
   readable for you.

While no username is configured, clicking the widget opens the configuration
dialog.

The widget stays visible for setup and errors when no previous state is known.
If a later connection error occurs, it keeps showing the last known state.
Once it has a valid username and is verified idle, its opacity goes to zero;
right-click the invisible area or wait for playback to start to interact with
it again.

## How it works

The widget polls:

```text
https://api.listenbrainz.org/1/user/<username>/playing-now
```

It uses the same ListenBrainz data as the official embeddable
[Playing Now widget](https://listenbrainz.readthedocs.io/en/latest/users/widgets.html),
but renders it natively in QML instead of embedding a web page.

The playing-now endpoint does not include `mbid_mapping` data, so cover art is
resolved in layers: direct `mbid_mapping` fields if present, a user-submitted
`release_mbid` or `release_group_mbid` via the Cover Art Archive, a
`recording_mbid` via the public ListenBrainz metadata endpoint, and finally a
token-authenticated `/1/metadata/lookup/` request like the official website.
Cover lookups are cached per track. If no token is configured and no cover art
can be resolved, the widget omits the artwork and renders as text only.

Requests include a proper `User-Agent` and stay well below ListenBrainz’s
one-request-per-second limit. HTTP 429 responses are handled using the
`X-RateLimit-Reset-In` header.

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
