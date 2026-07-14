pragma ComponentBehavior: Bound

import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

/**
 * All-apps grid for Overview — outer chrome matches OverviewWidget.
 */
Item {
    id: root

    required property var screen

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property var monitorData: HyprlandData.monitors.find(m => m.id === root.monitor?.id)

    readonly property int columns: Math.max(1, Math.floor(Number(Config.options?.overview?.appGrid?.columns ?? 6)))

    readonly property real iconSz: Number(Config.options?.overview?.appGrid?.iconSize ?? 34)

    readonly property real cfgDrawerW: Math.max(0, Number(Config.options?.overview?.appGrid?.customDrawerWidth ?? 0))
    readonly property real cfgDrawerMaxH: Math.max(0, Number(Config.options?.overview?.appGrid?.customDrawerMaxHeight ?? 0))

    readonly property real maxViewportFrac: Math.max(0.2, Math.min(0.95, Number(Config.options?.overview?.appGrid?.maxViewportHeightRatio ?? 0.55)))

    readonly property real pad: 10 /* inner padding, same family as workspace overview */

    readonly property real reservedL: monitorData?.reserved?.[0] ?? 0
    readonly property real reservedR: monitorData?.reserved?.[2] ?? 0

    readonly property real monitorUsableW: (monitorData?.transform % 2 === 1)
        ? ((monitor?.height ?? 0) - (monitorData?.reserved?.[1] ?? 0) - (monitorData?.reserved?.[3] ?? 0))
        : ((monitor?.width ?? 0) - reservedL - reservedR)

    /* Match workspace overview feel: scale × usable width, clamped */
    readonly property real scaledW: monitorUsableW * Math.max(Config.options.overview.scale, 0.08) / (monitor?.scale || 1)

    readonly property real computedPanelW: Math.min((screen?.width ?? 800) * 0.92, Math.max(scaledW, columns * 72))

    readonly property real panelW: cfgDrawerW > 0
        ? Math.min(cfgDrawerW, (screen?.width ?? 800) * 0.98)
        : computedPanelW

    readonly property real cellSpacing: Appearance.rounding.small
    readonly property real cellWidth: Math.floor((panelW - pad * 2 - cellSpacing * Math.max(0, columns - 1)) / columns)
    readonly property real cellHeight: iconSz + (Appearance.font.pixelSize.smaller + 4) + 18

    readonly property real ratioFlickMaxH: Math.max(140, Math.min(screen?.height ?? 600, monitor?.height ?? screen?.height ?? 600) * maxViewportFrac)

    readonly property real monitorH: Math.min(screen?.height ?? 600, monitor?.height ?? screen?.height ?? 600)

    readonly property real flickMaxH: cfgDrawerMaxH > 0
        ? Math.max(140, Math.min(cfgDrawerMaxH, monitorH * 0.95))
        : ratioFlickMaxH

    readonly property var appEntries: [...AppSearch.list].filter(entry => !!(entry?.name ?? "").length).sort((a, b) =>
        (a?.name ?? "").localeCompare((b?.name ?? "")))

    readonly property int entryCount: appEntries.length
    readonly property int rowCount: Math.max(1, Math.ceil(entryCount / columns))
    readonly property real scrollContentH: rowCount * (cellHeight + cellSpacing) - cellSpacing

    implicitWidth: surface.implicitWidth + Appearance.sizes.elevationMargin * 2
    implicitHeight: surface.implicitHeight + Appearance.sizes.elevationMargin * 2

    StyledRectangularShadow {
        target: surface
    }

    Rectangle {
        id: surface

        anchors.fill: parent
        anchors.margins: Appearance.sizes.elevationMargin

        implicitWidth: pad * 2 + gridWrap.viewportW

        implicitHeight: pad * 2 + gridWrap.visibleH

        radius: Appearance.rounding.large + pad
        color: Appearance.colors.colBackgroundSurfaceContainer
        clip: true

        StyledFlickable {

            id: gridWrap

            readonly property real viewportW: panelW

            anchors.fill: parent
            anchors.margins: pad

            readonly property real contentH: root.scrollContentH
            readonly property real visibleH: Math.min(contentH, flickMaxH)

            width: viewportW

            implicitWidth: viewportW

            implicitHeight: visibleH
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            contentWidth: viewportW

            contentHeight: innerWrapper.height

            interactive: contentHeight > visibleH

            Item {

                id: innerWrapper

                width: gridWrap.viewportW

                height: root.scrollContentH

                GridView {
                    id: appGrid

                    interactive: false

                    anchors {

                        left: parent.left

                        top: parent.top

                    }

                    width: innerWrapper.width

                    height: innerWrapper.height

                    cellWidth: root.cellWidth + root.cellSpacing
                    cellHeight: root.cellHeight + root.cellSpacing

                    model: root.appEntries

                    cacheBuffer: root.cellHeight * 20

                    populate: Transition {

                        NumberAnimation {
                            property: "opacity"
                            from: 0
                            to: 1

                            duration: Appearance.animation.elementMoveEnter.duration * 0.55
                            easing.type: Appearance.animation.elementMoveEnter.type
                            easing.bezierCurve: Appearance.animation.elementMoveEnter.bezierCurve

                        }

                    }

                    displaced: Transition {

                        NumberAnimation {
                            properties: "x,y"
                            duration: Appearance.animation.elementMove.duration
                            easing.type: Appearance.animation.elementMove.type
                            easing.bezierCurve: Appearance.animation.elementMove.bezierCurve

                        }

                    }

                    delegate: OverviewAppTile {

                        required property int index

                        width: root.cellWidth
                        height: root.cellHeight
                        desktopEntry: root.appEntries[index]

                        tileIconSize: root.iconSz

                    }

                }

            }

        }

    }

}

