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

    signal activated()

    Layout.minimumWidth: horizontal ? Kirigami.Units.gridUnit * 8 : Kirigami.Units.iconSizes.smallMedium
    Layout.preferredWidth: horizontal ? Kirigami.Units.gridUnit * 12 : Kirigami.Units.iconSizes.smallMedium
    Layout.maximumWidth: horizontal ? Kirigami.Units.gridUnit * 14 : Kirigami.Units.iconSizes.smallMedium
    Layout.minimumHeight: Kirigami.Units.iconSizes.smallMedium
    Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        onClicked: compact.activated()
    }

    RowLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        Item {
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.preferredHeight: Kirigami.Units.iconSizes.smallMedium
            Layout.alignment: Qt.AlignVCenter | Qt.AlignHCenter

            Kirigami.Icon {
                anchors.fill: parent
                visible: compactCover.status !== Image.Ready
                source: compact.isPlaying ? "media-playback-start-symbolic" : "audio-x-generic"
            }

            Image {
                id: compactCover
                anchors.fill: parent
                source: compact.coverUrl
                visible: status === Image.Ready && compact.coverUrl.length > 0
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
            elide: Text.ElideRight
            maximumLineCount: 1
            horizontalAlignment: Text.AlignLeft
        }
    }
}
