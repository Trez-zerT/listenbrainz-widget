import QtQuick
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

KCM.SimpleKCM {
    id: page

    property alias cfg_username: usernameField.text

    Kirigami.FormLayout {
        PlasmaComponents3.TextField {
            id: usernameField
            Kirigami.FormData.label: i18n("ListenBrainz username:")
            placeholderText: i18n("e.g. rob")
            Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        }

        PlasmaComponents3.Label {
            text: i18n("Use the username from your ListenBrainz profile URL: listenbrainz.org/user/<username>")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            wrapMode: Text.Wrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
        }
    }
}
