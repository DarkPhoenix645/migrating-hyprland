pragma ComponentBehavior: Bound

import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

Item {
    id: root

    required property var desktopEntry

    property real tileIconSize: 34

    implicitWidth: 88

    RippleButton {

        id: ripple

        anchors.fill: parent

        focusPolicy: Qt.NoFocus

        buttonRadius: Appearance.rounding.small
        colBackground: ColorUtils.transparentize(Appearance.colors.colPrimaryContainer, 1)
        colBackgroundHover: Appearance.colors.colPrimaryContainer
        colRipple: Appearance.colors.colPrimaryContainerActive

        clip: false

        onClicked: {
            GlobalStates.overviewOpen = false;
            if (root.desktopEntry?.execute)
                root.desktopEntry.execute();
        }

        HoverHandler {
            id: tileHoverHandler
        }

        StyledToolTip {
            delay: 400
            text: root.desktopEntry?.name ?? ""
            extraVisibleCondition: false
            alternativeVisibleCondition: (root.desktopEntry?.name ?? "").length > 0 && tileHoverHandler.hovered && appNameLabel.truncated
        }

        contentItem: ColumnLayout {

            spacing: 4

            IconImage {

                source: Quickshell.iconPath(root.desktopEntry?.icon ?? "", "image-missing")

                Layout.alignment: Qt.AlignHCenter

                implicitWidth: root.tileIconSize

                implicitHeight: root.tileIconSize

            }

            StyledText {

                id: appNameLabel

                Layout.fillWidth: true

                horizontalAlignment: Text.AlignHCenter

                text: root.desktopEntry?.name ?? ""

                color: Appearance.m3colors.m3onSurface

                font.pixelSize: Appearance.font.pixelSize.smaller

                wrapMode: Text.NoWrap

                elide: Text.ElideRight

                maximumLineCount: 1

            }

        }

    }

}
