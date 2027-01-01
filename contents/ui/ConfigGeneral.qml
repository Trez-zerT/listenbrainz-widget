import QtQuick
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls
import org.kde.plasma.components as PlasmaComponents3

KCM.SimpleKCM {
    id: page

    property alias cfg_username: usernameField.text
    property alias cfg_apiToken: tokenField.text
    property alias cfg_backgroundOpacity: opacitySlider.value
    property alias cfg_customFontColor: customFontColorCheck.checked
    property alias cfg_fontColor: fontColorButton.color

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

        PlasmaComponents3.TextField {
            id: tokenField
            Kirigami.FormData.label: i18n("ListenBrainz token (optional):")
            placeholderText: i18n("Used for album art lookup")
            echoMode: TextInput.Password
            Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        }

        PlasmaComponents3.Label {
            text: i18n("Only your username is required for playback. A token is needed only for album art lookup when your player does not submit MusicBrainz IDs. Find your token on your ListenBrainz settings page; it is sent only to the ListenBrainz API.")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
            wrapMode: Text.Wrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Background opacity:")

            PlasmaComponents3.Slider {
                id: opacitySlider
                from: 0
                to: 100
                stepSize: 1
                Layout.fillWidth: true
                Layout.minimumWidth: Kirigami.Units.gridUnit * 14
            }

            PlasmaComponents3.Label {
                text: Math.round(opacitySlider.value) + "%"
                Layout.minimumWidth: Kirigami.Units.gridUnit * 3
                horizontalAlignment: Text.AlignRight
            }
        }

        PlasmaComponents3.CheckBox {
            id: customFontColorCheck
            Kirigami.FormData.label: i18n("Text color:")
            text: i18n("Use a custom font color")
        }

        KQuickControls.ColorButton {
            id: fontColorButton
            Kirigami.FormData.label: i18n("Custom font color:")
            dialogTitle: i18n("Select Font Color")
            showAlphaChannel: false
            enabled: customFontColorCheck.checked
        }
    }
}
