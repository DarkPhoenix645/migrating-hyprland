import qs.modules.common
import qs.modules.common.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property bool shown: true

    /** Monospace 8 chars at `##.#` + unit; keep bar slot stable. */
    readonly property real labelColumnWidth: speedMetricsW.width + 4

    TextMetrics {
        id: speedMetricsW

        font {
            family: Appearance.font.family.monospace
            pixelSize: Appearance.font.pixelSize.small
        }

        text: "99.9GB/s"

    }

    /** Icons + two fixed labels + spacing. */
    readonly property real slotWidth: 20 + 4 + labelColumnWidth + 4 + 20 + 4 + labelColumnWidth

    clip: true

    visible: width > 0 && height > 0

    implicitWidth: shown ? slotWidth : 0

    implicitHeight: Appearance.sizes.barHeight

    RowLayout {
        id: netRowLayout

        width: root.slotWidth
        spacing: 4

        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter

        x: shown ? 0 : -root.slotWidth

        MaterialSymbol {
            Layout.alignment: Qt.AlignVCenter
            fill: 1
            font.weight: Font.Normal
            iconSize: Appearance.font.pixelSize.normal

            color: Appearance.colors.colOnSecondaryContainer

            text: "south"

        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: root.labelColumnWidth
            horizontalAlignment: Text.AlignRight

            color: Appearance.colors.colOnLayer1

            font {
                family: Appearance.font.family.monospace
                pixelSize: Appearance.font.pixelSize.small
            }
            maximumLineCount: 1

            text: NetworkThroughput.formattedDownload

        }

        MaterialSymbol {
            Layout.alignment: Qt.AlignVCenter
            fill: 1
            font.weight: Font.Normal
            iconSize: Appearance.font.pixelSize.normal

            color: Appearance.colors.colOnSecondaryContainer

            text: "north"

        }

        StyledText {
            Layout.alignment: Qt.AlignVCenter
            Layout.preferredWidth: root.labelColumnWidth
            horizontalAlignment: Text.AlignRight

            color: Appearance.colors.colOnLayer1

            font {
                family: Appearance.font.family.monospace
                pixelSize: Appearance.font.pixelSize.small
            }
            maximumLineCount: 1

            text: NetworkThroughput.formattedUpload

        }

    }

    Behavior on x {

        animation: Appearance.animation.elementMove.numberAnimation.createObject(this)

    }

    Behavior on implicitWidth {

        NumberAnimation {
            duration: Appearance.animation.elementMove.duration
            easing.type: Appearance.animation.elementMove.type
            easing.bezierCurve: Appearance.animation.elementMove.bezierCurve

        }

    }

}
