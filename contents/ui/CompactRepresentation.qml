import QtQuick
import QtQuick.Layouts

import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3

Item {
    id: compact

    property bool horizontal: true
    property bool isPlaying: false
    property string coverUrl: ""
    property string text: ""
    property real backgroundOpacity: 1.0
    property bool customFontColor: false
    property color fontColor: Kirigami.Theme.textColor
    property bool allowFallbackGraphic: false

    signal activated()

    readonly property color textColor: customFontColor ? fontColor : Kirigami.Theme.textColor
    readonly property bool coverReady: compactCover.status === Image.Ready && coverUrl.length > 0
    readonly property bool showArtwork: coverReady || allowFallbackGraphic

    Layout.minimumWidth: horizontal ? Kirigami.Units.gridUnit * 8 : Kirigami.Units.iconSizes.smallMedium
    Layout.preferredWidth: horizontal ? Kirigami.Units.gridUnit * 12 : Kirigami.Units.iconSizes.smallMedium
    Layout.maximumWidth: horizontal ? Kirigami.Units.gridUnit * 14 : Kirigami.Units.iconSizes.smallMedium
    Layout.minimumHeight: Kirigami.Units.iconSizes.smallMedium
    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium

    Rectangle {
        anchors.fill: parent
        radius: Kirigami.Units.smallSpacing
        color: Kirigami.Theme.backgroundColor
        opacity: compact.backgroundOpacity
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: compact.activated()
    }

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Item {
            visible: compact.showArtwork
            Layout.preferredWidth: visible ? Kirigami.Units.iconSizes.smallMedium : 0
            Layout.preferredHeight: visible ? Kirigami.Units.iconSizes.smallMedium : 0
            Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter

            Kirigami.Icon {
                anchors.fill: parent
                visible: !compact.coverReady && compact.allowFallbackGraphic
                source: compact.isPlaying ? "media-playback-start-symbolic" : "audio-x-generic"
            }

            Image {
                id: compactCover
                anchors.fill: parent
                source: compact.coverUrl
                visible: compact.coverReady
                asynchronous: true
                cache: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: Kirigami.Units.iconSizes.smallMedium * 2
                sourceSize.height: Kirigami.Units.iconSizes.smallMedium * 2
            }
        }

        PlasmaComponents3.Label {
            visible: compact.horizontal
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            text: compact.text
            color: compact.textColor
            elide: Text.ElideRight
            maximumLineCount: 1
            horizontalAlignment: Text.AlignLeft
        }
    }
}
