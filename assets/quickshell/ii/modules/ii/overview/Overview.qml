import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import Qt.labs.synchronizer
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

Scope {
    id: overviewScope
    property bool dontAutoCancelSearch: false

    function workspacesOverviewActive(): bool {
        const ov = GlobalStates.overviewPanelModeOverride;
        if (ov === "workspaces")
            return true;
        if (ov === "apps")
            return false;

        return Config.options.overview.mode === "workspaces";
    }

    /**
     * Hypr (examples — use your config name/path):
     *   bindrn = SUPER, exec, qs ipc call search appsToggle       # opens app grid / closes overlay
     *   bind = SUPER, TAB, exec, qs ipc call search workspacesOpen
     * If you bind both pressed+released Super, use only one to avoid double-firing appsToggle.
     */
    function appsToggle(): void {
        /* Any open panel (workspace or apps) closes first — avoids Super release after Super+TAB wrongly switching modes. */
        if (GlobalStates.overviewOpen) {
            GlobalStates.overviewOpen = false;
            GlobalStates.overviewPanelModeOverride = "";
            return;
        }

        GlobalStates.overviewPanelModeOverride = "apps";
        GlobalStates.overviewOpen = true;
    }

    function workspacesOpen(): void {
        GlobalStates.overviewPanelModeOverride = "workspaces";
        GlobalStates.overviewOpen = true;
    }

    PanelWindow {
        id: panelWindow
        property string searchingText: ""
        readonly property HyprlandMonitor monitor: Hyprland.monitorFor(panelWindow.screen)
        property bool monitorIsFocused: (Hyprland.focusedMonitor?.id == monitor?.id)
        visible: GlobalStates.overviewOpen

        WlrLayershell.namespace: "quickshell:overview"
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: GlobalStates.overviewOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        color: "transparent"

        mask: Region {
            item: GlobalStates.overviewOpen ? columnLayout : null
        }

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }

        Connections {
            target: GlobalStates
            function onOverviewOpenChanged() {
                if (!GlobalStates.overviewOpen) {
                    GlobalStates.overviewPanelModeOverride = "";
                    searchWidget.disableExpandAnimation();
                    overviewScope.dontAutoCancelSearch = false;
                    GlobalFocusGrab.dismiss();
                } else {
                    if (!overviewScope.dontAutoCancelSearch) {
                        searchWidget.cancelSearch();
                    }
                    GlobalFocusGrab.addDismissable(panelWindow);
                }
            }
        }

        Connections {
            target: GlobalFocusGrab
            function onDismissed() {
                GlobalStates.overviewOpen = false;
            }
        }
        implicitWidth: columnLayout.implicitWidth
        implicitHeight: columnLayout.implicitHeight

        function setSearchingText(text) {
            searchWidget.setSearchingText(text);
            searchWidget.focusFirstItem();
        }

        Column {
            id: columnLayout
            visible: GlobalStates.overviewOpen
            anchors {
                horizontalCenter: parent.horizontalCenter
                top: parent.top
            }
            spacing: -8

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    GlobalStates.overviewOpen = false;
                } else if (overviewScope.workspacesOverviewActive()) {
                    if (event.key === Qt.Key_Left) {
                        if (!panelWindow.searchingText)
                            Hyprland.dispatch("workspace r-1");
                    } else if (event.key === Qt.Key_Right) {
                        if (!panelWindow.searchingText)
                            Hyprland.dispatch("workspace r+1");
                    }
                }
            }

            SearchWidget {
                id: searchWidget
                anchors.horizontalCenter: parent.horizontalCenter
                Synchronizer on searchingText {
                    property alias source: panelWindow.searchingText
                }
            }

            Loader {
                id: overviewLoader
                anchors.horizontalCenter: parent.horizontalCenter
                active: GlobalStates.overviewOpen && (Config?.options.overview.enable ?? true)
                readonly property bool wsMode: overviewScope.workspacesOverviewActive()
                sourceComponent: wsMode ? overviewWorkspaceComponent : overviewAppGridComponent
            }
        }

        Component {

            id: overviewWorkspaceComponent

            OverviewWidget {

                screen: panelWindow.screen

                visible: (panelWindow.searchingText == "")

            }

        }

        Component {

            id: overviewAppGridComponent

            OverviewAppGrid {

                screen: panelWindow.screen

                visible: (panelWindow.searchingText == "")

            }

        }

    }

    function toggleClipboard() {
        if (GlobalStates.overviewOpen && overviewScope.dontAutoCancelSearch) {
            GlobalStates.overviewOpen = false;
            return;
        }
        overviewScope.dontAutoCancelSearch = true;
        GlobalStates.overviewPanelModeOverride = "apps";
        panelWindow.setSearchingText(Config.options.search.prefix.clipboard);
        GlobalStates.overviewOpen = true;
    }

    function toggleEmojis() {
        if (GlobalStates.overviewOpen && overviewScope.dontAutoCancelSearch) {
            GlobalStates.overviewOpen = false;
            return;
        }
        overviewScope.dontAutoCancelSearch = true;
        GlobalStates.overviewPanelModeOverride = "apps";
        panelWindow.setSearchingText(Config.options.search.prefix.emojis);
        GlobalStates.overviewOpen = true;
    }

    IpcHandler {
        target: "search"

        function toggle() {
            GlobalStates.overviewPanelModeOverride = "";
            GlobalStates.overviewOpen = !GlobalStates.overviewOpen;
        }

        /** App grid overlay (same as GlobalShortcut searchToggle / Super release typical bind). */
        function appsToggle() {
            overviewScope.appsToggle();
        }

        /** Workspace overview (bind to Super+TAB). */
        function workspacesOpen() {
            overviewScope.workspacesOpen();
        }

        function workspacesToggle() {
            GlobalStates.overviewPanelModeOverride = "";
            GlobalStates.overviewOpen = !GlobalStates.overviewOpen;
        }
        function close() {
            GlobalStates.overviewOpen = false;
        }
        function open() {
            GlobalStates.overviewPanelModeOverride = "";
            GlobalStates.overviewOpen = true;
        }
        function toggleReleaseInterrupt() {
            GlobalStates.superReleaseMightTrigger = false;
        }
        function clipboardToggle() {
            overviewScope.toggleClipboard();
        }
    }

    GlobalShortcut {
        name: "searchToggle"
        description: "Toggles apps overview on press"

        onPressed: {
            overviewScope.appsToggle();
        }
    }
    GlobalShortcut {
        name: "overviewWorkspacesClose"
        description: "Closes overview on press"

        onPressed: {
            GlobalStates.overviewOpen = false;
        }
    }
    GlobalShortcut {
        name: "overviewWorkspacesToggle"
        description: "Opens workspace overview (apps overview uses searchToggle / appsToggle)"

        onPressed: {
            overviewScope.workspacesOpen();
        }
    }

    GlobalShortcut {
        name: "overviewAppsToggle"
        description: "Toggles apps overview (alias for ipc search appsToggle)"

        onPressed: {
            overviewScope.appsToggle();
        }
    }

    GlobalShortcut {
        name: "overviewWorkspacesOpen"
        description: "Opens workspace overview (alias for ipc search workspacesOpen)"

        onPressed: {
            overviewScope.workspacesOpen();
        }
    }
    GlobalShortcut {
        name: "searchToggleRelease"
        description: "Toggles search on release"

        onPressed: {
            GlobalStates.superReleaseMightTrigger = true;
        }

        onReleased: {
            if (!GlobalStates.superReleaseMightTrigger) {
                GlobalStates.superReleaseMightTrigger = true;
                return;
            }
            overviewScope.appsToggle();
        }
    }
    GlobalShortcut {
        name: "searchToggleReleaseInterrupt"
        description: "Interrupts possibility of search being toggled on release. " + "This is necessary because GlobalShortcut.onReleased in quickshell triggers whether or not you press something else while holding the key. " + "To make sure this works consistently, use binditn = MODKEYS, catchall in an automatically triggered submap that includes everything."

        onPressed: {
            GlobalStates.superReleaseMightTrigger = false;
        }
    }
    GlobalShortcut {
        name: "overviewClipboardToggle"
        description: "Toggle clipboard query on overview widget"

        onPressed: {
            overviewScope.toggleClipboard();
        }
    }

    GlobalShortcut {
        name: "overviewEmojiToggle"
        description: "Toggle emoji query on overview widget"

        onPressed: {
            overviewScope.toggleEmojis();
        }
    }
}
