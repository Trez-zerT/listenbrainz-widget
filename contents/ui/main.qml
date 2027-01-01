import QtQuick

import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property string userAgent: "listenbrainz-widget/1.0.0 ( https://github.com/Trez-zerT/listenbrainz-widget )"
    readonly property string username: (Plasmoid.configuration.username || "").trim()
    readonly property string apiToken: (Plasmoid.configuration.apiToken || "").trim()
    readonly property real backgroundAlpha: {
        const value = Plasmoid.configuration.backgroundOpacity;
        if (value === undefined || value === null) {
            return 1;
        }
        return Math.max(0, Math.min(1, Number(value) / 100));
    }
    readonly property bool useCustomFontColor: !!Plasmoid.configuration.customFontColor
    readonly property color customTextColor: Plasmoid.configuration.fontColor || "#eff0f1"

    property string trackName: ""
    property string artistName: ""
    property string releaseName: ""
    property string coverUrl: ""
    property bool isPlaying: false
    property bool loadedOnce: false
    property bool hasData: false
    property bool loading: false
    property string errorMessage: ""
    property int requestSerial: 0
    property int refreshIntervalMs: 30000

    property string currentTrackKey: ""
    property var lastMetadata: null
    property var coverCache: ({})
    property int coverLookupSerial: 0
    property bool coverLookupPending: false
    property double lastApiRequestAt: 0

    // Keep the widget hidden when configured and verified idle.
    // Setup, loading, errors without prior data, and playing states stay visible.
    readonly property bool idleHidden: username.length > 0
        && hasData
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
        backgroundOpacity: root.backgroundAlpha
        customFontColor: root.useCustomFontColor
        fontColor: root.customTextColor
        allowFallbackGraphic: root.apiToken.length > 0
        onActivated: root.activate()
    }

    fullRepresentation: FullRepresentation {
        stateText: root.stateText
        headline: root.headline
        subline: root.subline
        isPlaying: root.isPlaying
        coverUrl: root.coverUrl
        errorMessage: root.errorMessage
        backgroundOpacity: root.backgroundAlpha
        customFontColor: root.useCustomFontColor
        fontColor: root.customTextColor
        allowFallbackGraphic: root.apiToken.length > 0
        onActivated: root.activate()
    }

    Timer {
        id: refreshTimer
        interval: root.refreshIntervalMs
        repeat: true
        running: root.username.length > 0
        onTriggered: root.refresh()
    }

    Timer {
        id: apiDelayTimer
        interval: 0
        repeat: false
        property var callback: null
        onTriggered: {
            const callback = apiDelayTimer.callback;
            apiDelayTimer.callback = null;
            if (callback) {
                callback();
            }
        }
    }

    Component.onCompleted: refresh()
    onUsernameChanged: refresh()
    onApiTokenChanged: {
        if (hasData && isPlaying && lastMetadata) {
            reResolveCurrentCover();
        }
    }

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
        hasData = false;
        loading = false;
        errorMessage = "";
        setRefreshInterval(30000);
    }

    function clearListen() {
        trackName = "";
        artistName = "";
        releaseName = "";
        coverUrl = "";
        isPlaying = false;
        lastMetadata = null;
        currentTrackKey = "";
        coverLookupPending = false;
        ++coverLookupSerial;
        apiDelayTimer.stop();
        apiDelayTimer.callback = null;
    }

    function setRefreshInterval(ms) {
        if (refreshIntervalMs === ms) {
            return;
        }
        refreshIntervalMs = ms;
        if (refreshTimer.running) {
            refreshTimer.restart();
        }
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

        lastApiRequestAt = Date.now();
        var xhr = new XMLHttpRequest();
        xhr.open("GET", "https://api.listenbrainz.org/1/user/" + encodeURIComponent(user) + "/playing-now", true);
        xhr.setRequestHeader("Accept", "application/json");
        xhr.setRequestHeader("User-Agent", userAgent);
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== 4 || serial !== requestSerial) {
                return;
            }
            if (xhr.status !== 200) {
                handleHttpError(xhr.status, xhr);
                return;
            }
            var data;
            try {
                data = JSON.parse(xhr.responseText);
            } catch (e) {
                finishTransientError(i18n("Could not read ListenBrainz response"));
                return;
            }
            setRefreshInterval(30000);
            var listens = (data && data.payload && data.payload.listens) ? data.payload.listens : [];
            if (listens.length > 0) {
                applyListen(listens[0]);
            } else {
                clearListen();
                loading = false;
                loadedOnce = true;
                hasData = true;
                errorMessage = "";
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
        lastMetadata = metadata;
        isPlaying = true;
        loading = false;
        loadedOnce = true;
        hasData = true;
        errorMessage = "";

        const key = trackKeyFor(metadata);
        const directCoverUrl = directCoverUrlFor(metadata);
        if (directCoverUrl.length > 0) {
            currentTrackKey = key;
            coverLookupPending = false;
            ++coverLookupSerial;
            apiDelayTimer.stop();
            apiDelayTimer.callback = null;
            coverUrl = directCoverUrl;
        } else if (key !== currentTrackKey) {
            currentTrackKey = key;
            coverUrl = "";
            resolveCoverAsync(metadata, key);
        }
    }

    function trackKeyFor(metadata) {
        const mapping = metadata.mbid_mapping || {};
        const info = metadata.additional_info || {};
        const recordingMbid = info.recording_mbid || mapping.recording_mbid || "";
        if (recordingMbid) {
            return "recording:" + recordingMbid;
        }
        return "text:" + (metadata.artist_name || "") + "\u0001"
            + (metadata.track_name || "") + "\u0001"
            + (metadata.release_name || "");
    }

    function caaThumbnailUrl(caaId, caaReleaseMbid) {
        return "https://archive.org/download/mbid-" + caaReleaseMbid
            + "/mbid-" + caaReleaseMbid + "-" + caaId + "_thumb250.jpg";
    }

    function coverArtReleaseUrl(releaseMbid) {
        return "https://coverartarchive.org/release/" + releaseMbid + "/front-250";
    }

    function directCoverUrlFor(metadata) {
        const mapping = metadata.mbid_mapping || {};
        const info = metadata.additional_info || {};

        if (mapping.caa_id && mapping.caa_release_mbid) {
            return caaThumbnailUrl(mapping.caa_id, mapping.caa_release_mbid);
        }

        const releaseMbid = info.release_mbid || metadata.release_mbid || mapping.release_mbid || "";
        if (releaseMbid) {
            return coverArtReleaseUrl(releaseMbid);
        }

        const releaseGroupMbid = info.release_group_mbid || mapping.release_group_mbid || "";
        if (releaseGroupMbid) {
            return "https://coverartarchive.org/release-group/" + releaseGroupMbid + "/front-250";
        }

        return "";
    }

    function reResolveCurrentCover() {
        if (!lastMetadata) {
            return;
        }
        const metadata = lastMetadata;
        const key = trackKeyFor(metadata);
        coverCache = ({});
        coverLookupPending = false;
        ++coverLookupSerial;
        apiDelayTimer.stop();
        apiDelayTimer.callback = null;

        const directCoverUrl = directCoverUrlFor(metadata);
        currentTrackKey = key;
        if (directCoverUrl.length > 0) {
            coverUrl = directCoverUrl;
            return;
        }
        coverUrl = "";
        resolveCoverAsync(metadata, key);
    }

    function resolveCoverAsync(metadata, key) {
        if (Object.prototype.hasOwnProperty.call(coverCache, key)) {
            coverUrl = coverCache[key];
            coverLookupPending = false;
            return;
        }

        const serial = ++coverLookupSerial;
        coverLookupPending = true;
        apiDelayTimer.stop();
        apiDelayTimer.callback = null;

        const mapping = metadata.mbid_mapping || {};
        const info = metadata.additional_info || {};
        const recordingMbid = info.recording_mbid || mapping.recording_mbid || "";

        if (recordingMbid) {
            lookupRecordingCover(metadata, key, recordingMbid, serial);
        } else if (apiToken.length > 0) {
            lookupCoverByName(metadata, key, serial);
        } else {
            finishCoverLookup("", key, serial);
        }
    }

    function lookupRecordingCover(metadata, key, recordingMbid, serial) {
        const url = "https://api.listenbrainz.org/1/metadata/recording/?recording_mbids="
            + encodeURIComponent(recordingMbid) + "&inc=release";

        scheduleApiGet(url, { "Accept": "application/json" }, serial, function(status, xhr) {
            if (serial !== coverLookupSerial) {
                return;
            }
            if (status === 429) {
                applyRateLimitBackoff(xhr);
                finishCoverLookup("", key, serial);
                return;
            }
            if (status === 200) {
                let data;
                try {
                    data = JSON.parse(xhr.responseText);
                } catch (e) {
                    data = null;
                }
                const entry = data ? (data[recordingMbid] || data[recordingMbid.toLowerCase()]) : null;
                const release = entry && entry.release ? entry.release : null;
                if (release) {
                    if (release.caa_id && release.caa_release_mbid) {
                        finishCoverLookup(caaThumbnailUrl(release.caa_id, release.caa_release_mbid), key, serial);
                        return;
                    }
                    if (release.mbid) {
                        finishCoverLookup(coverArtReleaseUrl(release.mbid), key, serial);
                        return;
                    }
                }
            }

            if (apiToken.length > 0) {
                lookupCoverByName(metadata, key, serial);
            } else {
                finishCoverLookup("", key, serial);
            }
        });
    }

    function lookupCoverByName(metadata, key, serial) {
        const token = apiToken;
        if (token.length === 0 || !metadata.track_name || !metadata.artist_name) {
            finishCoverLookup("", key, serial);
            return;
        }

        let url = "https://api.listenbrainz.org/1/metadata/lookup/"
            + "?recording_name=" + encodeURIComponent(metadata.track_name)
            + "&artist_name=" + encodeURIComponent(metadata.artist_name)
            + "&metadata=true&inc=release";
        if (metadata.release_name) {
            url += "&release_name=" + encodeURIComponent(metadata.release_name);
        }

        scheduleApiGet(url, {
            "Accept": "application/json",
            "Authorization": "Token " + token
        }, serial, function(status, xhr) {
            if (serial !== coverLookupSerial) {
                return;
            }
            if (status === 429) {
                applyRateLimitBackoff(xhr);
                finishCoverLookup("", key, serial);
                return;
            }
            if (status !== 200) {
                finishCoverLookup("", key, serial);
                return;
            }

            let data;
            try {
                data = JSON.parse(xhr.responseText);
            } catch (e) {
                finishCoverLookup("", key, serial);
                return;
            }

            const release = data && data.metadata && data.metadata.release
                ? data.metadata.release
                : null;
            if (release) {
                if (release.caa_id && release.caa_release_mbid) {
                    finishCoverLookup(caaThumbnailUrl(release.caa_id, release.caa_release_mbid), key, serial);
                    return;
                }
                if (release.mbid) {
                    finishCoverLookup(coverArtReleaseUrl(release.mbid), key, serial);
                    return;
                }
            }
            if (data && data.release_mbid) {
                finishCoverLookup(coverArtReleaseUrl(data.release_mbid), key, serial);
                return;
            }
            finishCoverLookup("", key, serial);
        });
    }

    function scheduleApiGet(url, headers, serial, callback) {
        function sendRequest() {
            if (serial !== coverLookupSerial) {
                return;
            }
            lastApiRequestAt = Date.now();
            var xhr = new XMLHttpRequest();
            xhr.open("GET", url, true);
            xhr.setRequestHeader("User-Agent", userAgent);
            for (const key in headers) {
                if (Object.prototype.hasOwnProperty.call(headers, key)) {
                    xhr.setRequestHeader(key, headers[key]);
                }
            }
            xhr.onreadystatechange = function() {
                if (xhr.readyState !== 4 || serial !== coverLookupSerial) {
                    return;
                }
                callback(xhr.status, xhr);
            };
            xhr.send();
        }

        const delay = Math.max(0, 1000 - (Date.now() - lastApiRequestAt));
        if (delay <= 0) {
            sendRequest();
            return;
        }
        apiDelayTimer.stop();
        apiDelayTimer.interval = delay;
        apiDelayTimer.callback = sendRequest;
        apiDelayTimer.start();
    }

    function finishCoverLookup(url, key, serial) {
        if (serial !== coverLookupSerial) {
            return;
        }
        coverLookupPending = false;
        coverUrl = url;
        const cache = coverCache;
        cache[key] = url;
        const keys = Object.keys(cache);
        if (keys.length > 100) {
            delete cache[keys[0]];
        }
        coverCache = cache;
    }

    function rateLimitDelayMs(xhr) {
        let seconds = NaN;
        if (xhr) {
            const resetIn = xhr.getResponseHeader("X-RateLimit-Reset-In");
            if (resetIn) {
                seconds = parseInt(resetIn, 10);
            }
            if (!isFinite(seconds)) {
                const reset = xhr.getResponseHeader("X-RateLimit-Reset");
                if (reset) {
                    const epoch = parseInt(reset, 10);
                    if (isFinite(epoch)) {
                        seconds = Math.max(0, epoch - Math.floor(Date.now() / 1000));
                    }
                }
            }
        }
        if (!isFinite(seconds) || seconds < 0) {
            seconds = 30;
        }
        return seconds * 1000;
    }

    function applyRateLimitBackoff(xhr) {
        setRefreshInterval(Math.max(30000, rateLimitDelayMs(xhr) + 1000));
    }

    function handleHttpError(status, xhr) {
        if (status === 0) {
            finishTransientError(i18n("Could not connect to ListenBrainz"));
        } else if (status === 404) {
            finishPermanentError(i18n("ListenBrainz user not found"));
        } else if (status === 429) {
            applyRateLimitBackoff(xhr);
            finishTransientError(i18n("ListenBrainz rate limit reached"));
        } else if (status >= 500) {
            finishTransientError(i18n("ListenBrainz unavailable (HTTP %1)", status));
        } else {
            finishPermanentError(i18n("ListenBrainz error (HTTP %1)", status));
        }
    }

    function finishTransientError(message) {
        loading = false;
        if (hasData) {
            errorMessage = "";
            return;
        }
        errorMessage = message;
        loadedOnce = true;
    }

    function finishPermanentError(message) {
        clearListen();
        hasData = false;
        errorMessage = message;
        loading = false;
        loadedOnce = true;
        setRefreshInterval(30000);
    }
}
