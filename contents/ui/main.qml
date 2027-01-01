import QtQuick

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property string username: (Plasmoid.configuration.username || "").trim()

    property string trackName: ""
    property string artistName: ""
    property string releaseName: ""
    property string coverUrl: ""
    property bool isPlaying: false
    property bool loadedOnce: false
    property bool loading: false
    property string errorMessage: ""
    property int requestSerial: 0

    // Keep the widget hidden when configured and verified idle.
    // Setup, loading and error states stay visible.
    readonly property bool idleHidden: username.length > 0
        && loadedOnce
        && !errorMessage
        && !isPlaying

    opacity: idleHidden ? 0 : 1

    Behavior on opacity {
        NumberAnimation {
            duration: 200
            easing.type: Easing.InOutQuad
        }
    }

    readonly property string headline: {
        if (!username) {
            return i18n("ListenBrainz");
        }
        if (errorMessage) {
            return i18n("ListenBrainz");
        }
        if (isPlaying) {
            return trackName;
        }
        if (!loadedOnce) {
            return i18n("Loading…");
        }
        return i18n("Nothing playing");
    }

    readonly property string subline: {
        if (!username) {
            return i18n("Click here to set your username");
        }
        if (errorMessage) {
            return errorMessage;
        }
        if (isPlaying) {
            const parts = [];
            if (artistName) {
                parts.push(artistName);
            }
            if (releaseName) {
                parts.push(releaseName);
            }
            return parts.join(" — ");
        }
        return username;
    }

    readonly property string stateText: {
        if (!username) {
            return i18n("Setup");
        }
        if (errorMessage) {
            return i18n("Error");
        }
        if (isPlaying) {
            return i18n("Now playing");
        }
        if (!loadedOnce) {
            return i18n("Loading…");
        }
        return "";
    }

    readonly property string compactText: {
        if (!username || errorMessage) {
            return i18n("ListenBrainz");
        }
        if (isPlaying) {
            return trackName;
        }
        if (!loadedOnce) {
            return i18n("Loading…");
        }
        return i18n("Nothing playing");
    }

    toolTipMainText: {
        if (!username) {
            return i18n("ListenBrainz Now Playing");
        }
        if (errorMessage) {
            return errorMessage;
        }
        if (isPlaying) {
            return trackName;
        }
        if (!loadedOnce) {
            return i18n("Loading…");
        }
        return i18n("Nothing playing");
    }

    toolTipSubText: {
        if (!username) {
            return i18n("Click to set your username");
        }
        if (errorMessage) {
            return username;
        }
        if (isPlaying) {
            return subline.length > 0 ? i18n("Now playing") + " — " + subline : i18n("Now playing");
        }
        return username;
    }

    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar ? fullRepresentation : null

    compactRepresentation: CompactRepresentation {
        horizontal: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
        isPlaying: root.isPlaying
        coverUrl: root.coverUrl
        text: root.compactText
        onActivated: root.activate()
    }

    fullRepresentation: FullRepresentation {
        stateText: root.stateText
        headline: root.headline
        subline: root.subline
        isPlaying: root.isPlaying
        coverUrl: root.coverUrl
        errorMessage: root.errorMessage
        onActivated: root.activate()
    }

    Timer {
        id: refreshTimer
        interval: 30000
        repeat: true
        running: root.username.length > 0
        onTriggered: root.refresh()
    }

    Component.onCompleted: refresh()
    onUsernameChanged: refresh()

    function activate() {
        if (username.length === 0) {
            const configureAction = Plasmoid.internalAction("configure");
            if (configureAction) {
                configureAction.trigger();
            }
            return;
        }
        Qt.openUrlExternally("https://listenbrainz.org/user/" + encodeURIComponent(username) + "/");
    }

    function resetState() {
        clearListen();
        loadedOnce = false;
        loading = false;
        errorMessage = "";
    }

    function clearListen() {
        trackName = "";
        artistName = "";
        releaseName = "";
        coverUrl = "";
        isPlaying = false;
    }

    function refresh() {
        var user = username;
        var serial = ++requestSerial;

        if (!user) {
            resetState();
            return;
        }

        loading = true;
        errorMessage = "";

        var xhr = new XMLHttpRequest();
        xhr.open("GET", "https://api.listenbrainz.org/1/user/" + encodeURIComponent(user) + "/playing-now", true);
        xhr.setRequestHeader("Accept", "application/json");
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== 4 || serial !== requestSerial) {
                return;
            }
            if (xhr.status !== 200) {
                handleHttpError(xhr.status);
                return;
            }
            var data;
            try {
                data = JSON.parse(xhr.responseText);
            } catch (e) {
                finishError(i18n("Could not read ListenBrainz response"));
                return;
            }
            var listens = (data && data.payload && data.payload.listens) ? data.payload.listens : [];
            if (listens.length > 0) {
                applyListen(listens[0]);
            } else {
                clearListen();
                loading = false;
                loadedOnce = true;
            }
        };
        xhr.send();
    }

    function applyListen(listen) {
        const metadata = (listen && listen.track_metadata) ? listen.track_metadata : {};
        const mapping = metadata.mbid_mapping || {};

        trackName = metadata.track_name || mapping.recording_name || i18n("Unknown track");
        artistName = metadata.artist_name || "";
        releaseName = metadata.release_name || mapping.release_name || "";
        coverUrl = coverUrlFor(metadata);
        isPlaying = true;
        loading = false;
        loadedOnce = true;
        errorMessage = "";
    }

    function coverUrlFor(metadata) {
        const mapping = metadata.mbid_mapping || {};
        const info = metadata.additional_info || {};

        if (mapping.caa_id && mapping.caa_release_mbid) {
            return "https://archive.org/download/mbid-" + mapping.caa_release_mbid
                + "/mbid-" + mapping.caa_release_mbid + "-" + mapping.caa_id + "_thumb250.jpg";
        }

        const releaseMbid = info.release_mbid || metadata.release_mbid || mapping.release_mbid || "";
        if (releaseMbid) {
            return "https://coverartarchive.org/release/" + releaseMbid + "/front-250";
        }

        return "";
    }

    function handleHttpError(status) {
        if (status === 404) {
            finishError(i18n("ListenBrainz user not found"));
        } else if (status === 0) {
            finishError(i18n("Could not connect to ListenBrainz"));
        } else {
            finishError(i18n("ListenBrainz error (HTTP %1)", status));
        }
    }

    function finishError(message) {
        clearListen();
        errorMessage = message;
        loading = false;
        loadedOnce = true;
    }
}
