pragma Singleton
pragma ComponentBehavior: Bound

import qs.modules.common
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Tracks default-route NIC upload/download rates from /proc/net/dev deltas.
 */
Singleton {
    id: root

    property string activeInterface: ""
    property real downloadBps: 0
    property real uploadBps: 0
    property string formattedDownload: "00.0 B/s"
    property string formattedUpload: "00.0 B/s"

    property real _rxPrev: -1
    property real _txPrev: -1

    readonly property int _intervalMs: Math.max(
        Config?.options.bar.resources.networkThroughputIntervalMs ?? 1000,
        250)

    function excludedIface(iface: string): bool {
        if (!iface || iface === "lo")
            return true;
        return iface.startsWith("docker") ||
            iface.startsWith("veth") ||
            iface.startsWith("br-") ||
            iface.startsWith("virbr");
    }

    function parseDefaultIface(routeText: string): string {
        const lines = routeText.split(/\n/);
        for (let ri = 0; ri < lines.length; ++ri) {
            const line = (lines[ri] ?? "").trim();
            if (!line || line.startsWith("Iface"))
                continue;
            const parts = line.split(/\s+/);
            if (parts.length >= 2 && parts[1] === "00000000")
                return parts[0];
        }
        return "";
    }

    function ifaceCounters(devText: string, iface: string): var {
        const lines = devText.split(/\n/);
        for (let di = 0; di < lines.length; ++di) {
            const m = (/^\s*(\w+):\s*(.+)$/).exec(lines[di] ?? "");
            if (!m)
                continue;
            const iname = m[1];
            if (iname !== iface)
                continue;
            const nums = m[2].trim().split(/\s+/).map(Number);
            if (nums.length >= 9)
                return {
                    rx: nums[0],
                    tx: nums[8],
                    found: true
                };
            return {
                rx: 0,
                tx: 0,
                found: false
            };
        }
        return {
            rx: 0,
            tx: 0,
            found: false
        };
    }

    function aggregateCounters(devText: string): var {
        const lines = devText.split(/\n/);
        let rxSum = 0;
        let txSum = 0;
        const picked = [];
        for (let di = 0; di < lines.length; ++di) {
            const m = (/^\s*(\w+):\s*(.+)$/).exec(lines[di] ?? "");
            if (!m)
                continue;
            const iname = m[1];
            if (root.excludedIface(iname))
                continue;
            const nums = m[2].trim().split(/\s+/).map(Number);
            if (nums.length >= 9) {
                rxSum += nums[0];
                txSum += nums[8];
                if (picked.length < 5)
                    picked.push(iname);
            }
        }
        return {
            rx: rxSum,
            tx: txSum,
            label: picked.length ? picked.join("+") : ""
        };
    }

    /**
     * Fixed width: `##.#` + 4-char unit suffix (`00.0 B/s` … `99.9GB/s`).
     * Picks smallest SI step so mantissa stays &lt; 100 (except at GB/s cap).
     */
    function formatSpeed(bytesPerSec: real): string {
        if (!isFinite(bytesPerSec) || bytesPerSec < 0)
            bytesPerSec = 0;
        const suf = [" B/s", "KB/s", "MB/s", "GB/s"];
        let u = 0;
        while (bytesPerSec / Math.pow(1024, u) >= 100 && u < 3)
            u++;

        let v = bytesPerSec / Math.pow(1024, u);
        v = Math.min(99.9, v);
        let r = Math.round(v * 10) / 10;
        let ip = Math.floor(r + 1e-9);
        let tenth = Math.round((r - ip) * 10);
        if (tenth === 10) {
            tenth = 0;
            ip++;
        }

        if (ip >= 100) {
            ip = 99;
            tenth = 9;
        }

        const d0 = Math.floor(ip / 10) % 10;
        const d1 = ip % 10;
        return `${d0}${d1}.${tenth}${suf[u]}`;
    }

    FileView {
        id: fileRoute

        path: "/proc/net/route"
    }

    FileView {
        id: fileDev

        path: "/proc/net/dev"
    }

    Timer {
        interval: root._intervalMs
        repeat: true
        running: true

        onTriggered: {
            fileRoute.reload();
            fileDev.reload();

            const routeText = fileRoute.text();
            const devText = fileDev.text();
            const hinted = root.parseDefaultIface(routeText);

            let rxCur = 0;
            let txCur = 0;
            let ifLabel = hinted;

            if (hinted) {
                const st = root.ifaceCounters(devText, hinted);
                if (st.found) {
                    rxCur = st.rx;
                    txCur = st.tx;
                } else {
                    const agg = root.aggregateCounters(devText);
                    rxCur = agg.rx;
                    txCur = agg.tx;
                    ifLabel = agg.label ?? hinted;
                }
            } else {
                const agg = root.aggregateCounters(devText);
                rxCur = agg.rx;
                txCur = agg.tx;
                ifLabel = agg.label || "";
            }

            root.activeInterface = ifLabel;

            /* First measurement */
            if (root._rxPrev < 0) {
                root._rxPrev = rxCur;
                root._txPrev = txCur;
                root.downloadBps = 0;
                root.uploadBps = 0;
                root.formattedDownload = root.formatSpeed(0);
                root.formattedUpload = root.formatSpeed(0);
                return;
            }

            const elapsedSec = interval / 1000;
            const rd = Math.max(rxCur - root._rxPrev, 0) / elapsedSec;
            const td = Math.max(txCur - root._txPrev, 0) / elapsedSec;

            root._rxPrev = rxCur;
            root._txPrev = txCur;

            root.downloadBps = rd;
            root.uploadBps = td;
            root.formattedDownload = root.formatSpeed(rd);
            root.formattedUpload = root.formatSpeed(td);

            interval = root._intervalMs;
        }
    }

}
