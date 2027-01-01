import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

Item {
    id: full

    property string stateText: ""
    property string headline: ""
    property string subline: ""
    property bool isPlaying: false
    property string coverUrl: ""
    property string errorMessage: ""

    signal activated()

    Layout.minimumWidth: Kirigami.Units.gridUnit * 14
    Layout.preferredWidth: Kirigami.Units.gridUnit * 18
    Layout.minimumHeight: Kirigami.Units.gridUnit * 4
    Layout.preferredHeight: Kirigami.Units.gridUnit * 4

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: full.activated()
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        spacing: Kirigami.Units.smallSpacing * 2

        Item {
            Layout.preferredWidth: Kirigami.Units.iconSizes.large
            Layout.preferredHeight: Kirigami.Units.iconSizes.large
            Layout.alignment: Qt.AlignVCenter

            Kirigami.Icon {
                anchors.fill: parent
                visible: fullCover.status !== Image.Ready
                source: full.errorMessage.length > 0 ? "dialog-warning-symbolic" : "audio-x-generic"
                opacity: full.isPlaying ? 1.0 : 0.6
            }

            Image {
                id: fullCover
                anchors.fill: parent
                source: full.coverUrl
                visible: status === Image.Ready && full.coverUrl.length > 0
                asynchronous: true
                cache: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: Kirigami.Units.iconSizes.large * 2
                sourceSize.height: Kirigami.Units.iconSizes.large * 2
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            PlasmaComponents3.Label {
                visible: text.length > 0
                Layout.fillWidth: true
                text: full.stateText
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: full.headline
                font.bold: true
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: full.subline
                opacity: 0.8
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }
}
