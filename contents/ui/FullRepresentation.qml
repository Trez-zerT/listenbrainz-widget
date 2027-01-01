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
    property real backgroundOpacity: 1.0
    property bool customFontColor: false
    property color fontColor: Kirigami.Theme.textColor
    property bool allowFallbackGraphic: false

    signal activated()

    readonly property color textColor: customFontColor ? fontColor : Kirigami.Theme.textColor
    readonly property bool coverReady: fullCover.status === Image.Ready && coverUrl.length > 0
    readonly property bool showArtwork: coverReady || allowFallbackGraphic

    Layout.minimumWidth: Kirigami.Units.gridUnit * 14
    Layout.preferredWidth: Kirigami.Units.gridUnit * 18
    Layout.minimumHeight: Kirigami.Units.gridUnit * 4
    Layout.preferredHeight: Kirigami.Units.gridUnit * 4

    Rectangle {
        anchors.fill: parent
        radius: Kirigami.Units.smallSpacing
        color: Kirigami.Theme.backgroundColor
        opacity: full.backgroundOpacity
    }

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
            visible: full.showArtwork
            Layout.preferredWidth: visible ? Kirigami.Units.iconSizes.large : 0
            Layout.preferredHeight: visible ? Kirigami.Units.iconSizes.large : 0
            Layout.alignment: Qt.AlignVCenter

            Kirigami.Icon {
                anchors.fill: parent
                visible: !full.coverReady && full.allowFallbackGraphic
                source: full.errorMessage.length > 0 ? "dialog-warning-symbolic" : "audio-x-generic"
                opacity: full.isPlaying ? 1.0 : 0.6
            }

            Image {
                id: fullCover
                anchors.fill: parent
                source: full.coverUrl
                visible: full.coverReady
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
                color: full.textColor
                font: Kirigami.Theme.smallFont
                opacity: 0.7
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: full.headline
                color: full.textColor
                font.bold: true
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            PlasmaComponents3.Label {
                Layout.fillWidth: true
                text: full.subline
                color: full.textColor
                opacity: 0.8
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }
}
