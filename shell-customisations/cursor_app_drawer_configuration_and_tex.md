# App drawer configuration and text overflow
_Exported on 14/07/2026 at 20:53:21 GMT+5:30 from Cursor (2.6.19)_

---

**User**

add a config option for the custom app drawer height and width, also ensure that all app names are single line with ellipses for overflowing text, show complete text in a tooltip on hover


---

**Cursor**

Exploring the codebase to locate the app drawer and configuration patterns.



Implementing: the apps overview grid (`OverviewAppGrid`) is the custom app drawer. Adding configurable width/max height, forcing single-line app titles with ellipses, and tooltips when text is truncated.



Fixing StyledToolTip visibility: with default `extraVisibleCondition: true`, visibility requires `parent.hovered`, which RippleButton may not set. Using `alternativeVisibleCondition` for hover detection. Removing the unused import.



Aligning the search row tooltip with the app grid: show the full name whenever the row is hovered.



Showing the tooltip only when text is elided (overflowing), per your wording.



Here is what was implemented.

### Config (`overview.appGrid`)

In `Config.qml`, two optional knobs were added (default **0** = keep the old behavior):

- **`customDrawerWidth`** — panel width in px. When `> 0`, the grid uses that width (capped at 98% of screen width) instead of the scale/columns-based width.
- **`customDrawerMaxHeight`** — max height of the scrollable grid in px. When `> 0`, that value is used (clamped between 140 px and 95% of monitor height). When **0**, height still comes from **`maxViewportHeightRatio`** (the existing “App grid max height (%)” setting).

`cellLabelMaxLines` remains in the schema for older configs but is fixed at **1** with a comment; titles are always one line.

### UI (settings)

Under **Interface → Overview → App grid**, the old “App name lines” control was removed. There is now a row for **App drawer width (px)** and **App drawer max height (px)**, plus a tooltip on **App grid max height (%)** explaining it applies only when custom max height is 0.

### App names: one line, ellipsis, tooltip

- **`OverviewAppTile.qml`** — label uses `wrapMode: Text.NoWrap`, `maximumLineCount: 1`, `elide: Text.ElideRight`. A **`HoverHandler`** drives **`StyledToolTip`** with the full name when the label is **`truncated`** (so you only get a tooltip when text is actually cut off).
- **`SearchItem.qml`** — the main name `StyledText` gets the same single-line + elide treatment, plus **`HoverHandler`** + **`StyledToolTip`** with plain **`itemName`** when **`nameText.truncated`**.

### Translations

New strings were added to `translations/en_US.json` for the settings labels and tooltips.

**Manual JSON example:**

```json
"overview": {
  "appGrid": {
    "customDrawerWidth": 960,
    "customDrawerMaxHeight": 720,
    "maxViewportHeightRatio": 0.55
  }
}
```

With `customDrawerMaxHeight` set, `maxViewportHeightRatio` is ignored for the drawer height until you set `customDrawerMaxHeight` back to **0**.

---

**User**

what does pressing the session button in the right sidebar do, how is the lock power off etc menu shown


---

**Cursor**

Tracing the right sidebar session button and how the power/lock menu is shown.



Here’s how it works in your **ii** setup.

### What the Session button does

In `SidebarRightContent.qml`, the last `QuickToggleButton` in the vertical strip (`power_settings_new`) runs:

```289:294:modules/ii/sidebarRight/SidebarRightContent.qml
            QuickToggleButton {
                toggled: false
                buttonIcon: "power_settings_new"
                onClicked: {
                    GlobalStates.sessionOpen = true;
                }
```

So it only sets **`GlobalStates.sessionOpen = true`**. It does **not** close the sidebar in that handler (unlike Settings, which sets `sidebarRightOpen = false`).

### How the lock / power menu is shown

`SessionScreen.qml` is loaded from the **ii** panel family (`IllogicalImpulseFamily.qml` via `PanelLoader { component: SessionScreen {} }`).

The session UI is a **`Loader`** whose **`active`** flag is tied to that global:

```18:24:modules/ii/sessionScreen/SessionScreen.qml
    Loader {
        id: sessionLoader
        active: GlobalStates.sessionOpen
        onActiveChanged: {
            if (sessionLoader.active)
                SessionWarnings.refresh();
        }
```

When `sessionOpen` becomes true, the loader instantiates a **`PanelWindow`** (Wayland layer-shell overlay):

```35:48:modules/ii/sessionScreen/SessionScreen.qml
        sourceComponent: PanelWindow { // Session menu
            id: sessionRoot
            visible: sessionLoader.active
            property string subtitle

            function hide() {
                GlobalStates.sessionOpen = false;
            }

            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:session"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
```

So the “menu” is a **full-screen overlay** on the focused monitor (`implicitWidth` / `implicitHeight` from `focusedScreen`), semi-transparent background, with a **click-outside** `MouseArea` that calls `hide()` (sets `sessionOpen` false). **Escape** also closes it.

The actual actions are **`SessionActionButton`** instances in a grid: Lock, Sleep, Logout, Task Manager, Hibernate, Shutdown, Reboot, Reboot to firmware — each calls the **`Session`** service (`Session.lock()`, `Session.poweroff()`, etc.) and then hides the overlay.

The same `GlobalStates.sessionOpen` flag is also toggled by **IPC** (`qs ipc call session toggle` / `open` / `close`) and **global shortcuts** (`sessionToggle`, `sessionOpen`, `sessionClose`) defined at the bottom of `SessionScreen.qml`.

