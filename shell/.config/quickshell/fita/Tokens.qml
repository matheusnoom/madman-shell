pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property color cVoid: "#050506"
    readonly property color cBar: "#09090b"
    readonly property color cSurface: "#0f0f12"
    readonly property color cRaised: "#15151a"
    readonly property color cHover: "#1c1c22"
    readonly property color cActive: "#23232b"
    readonly property color cLine: "#22222a"
    readonly property color cLineStrong: "#34343f"
    readonly property color cText: "#f0ece4"
    readonly property color cTextDim: "#a3a8b3"
    readonly property color cTextFaint: "#7d8290"
    readonly property color cAccent: "#ff1e2e"
    readonly property color cAccentDim: "#7e0a18"
    readonly property color cUrgent: "#ff1e2e"
    readonly property color cSteel: "#8ca6c4"     // steel: info, links, "ok"
    readonly property color cSteelDim: "#3d4a61"  // deep steel (--c-steel-dim)
    readonly property color cCream: "#f3dcc0"     // cream/amber: warm, prompt, selection
    readonly property color cSand: "#c99b65"      // amber

    // Mix two opaque colors (same as color-mix(in srgb, b t%, a)).
    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }

    readonly property color cCode: mix(cSurface, cAccent, 0.55)
    readonly property color cAccentSoft: Qt.rgba(cAccent.r, cAccent.g, cAccent.b, 0.07)
    readonly property color cAccentTrail: Qt.rgba(cAccent.r, cAccent.g, cAccent.b, 0.12)
    readonly property color cVeil: Qt.rgba(cVoid.r, cVoid.g, cVoid.b, 0.55)
    // Lock backdrop gradient stops (void color at these opacities).
    readonly property color cVeilTop: Qt.rgba(cVoid.r, cVoid.g, cVoid.b, 0.42)
    readonly property color cVeilFaint: Qt.rgba(cVoid.r, cVoid.g, cVoid.b, 0.08)
    readonly property color cVeilBottom: Qt.rgba(cVoid.r, cVoid.g, cVoid.b, 0.86)
    // Bar surface at 82% opacity (lock field background).
    readonly property color cBarGlass: Qt.rgba(cBar.r, cBar.g, cBar.b, 0.82)
    // Accent strokes at reduced opacity (volume arc).
    readonly property color cAccentHalf: Qt.rgba(cAccent.r, cAccent.g, cAccent.b, 0.5)
    readonly property color cAccentStrong: Qt.rgba(cAccent.r, cAccent.g, cAccent.b, 0.8)
    readonly property color cShadow: Qt.rgba(0, 0, 0, 0.75)

    // Optional NB Architekt Pro R; JetBrains Mono Nerd Font is the fallback.
    readonly property string fontUi: "NB Architekt Pro R"
    readonly property int fsBar: 15
    readonly property int fsPanel: 15
    readonly property int fsMicro: 12
    readonly property real lh: 1.45
    readonly property real lsLabel: 0.08

    readonly property int barH: 44
    readonly property int barPadX: 14
    readonly property int modH: 30
    readonly property int modGap: 4
    readonly property int panelW: 340
    readonly property int panelOffset: 8
    readonly property int islandGap: 6
    readonly property int islandZone: islandGap + barH
    readonly property int panelTop: islandGap + barH + panelOffset
    readonly property int panelRight: islandGap
    readonly property int sp1: 4
    readonly property int sp2: 8
    readonly property int sp3: 12
    readonly property int sp4: 16
    readonly property int rSm: 4
    readonly property int rMd: 6
    readonly property int rLg: 10
    readonly property int rWindow: 6
    readonly property int rowH: 38

    readonly property int iconBar: 20
    readonly property int iconPanel: 18
    readonly property int iconSm: 15

    readonly property int headH: 26
    readonly property int btnH: 30
    readonly property int btnFs: 13
    readonly property int ibtnSize: 30
    readonly property int switchW: 32
    readonly property int switchH: 18
    readonly property int switchPin: 14
    readonly property int quickH: 52
    readonly property int sliderH: 32
    readonly property int segH: 5
    readonly property int bsegH: 10
    readonly property int profileH: 32
    readonly property int badgeH: 18
    readonly property int badgeFs: 11
    readonly property int coverSize: 52
    readonly property int netListMax: 228

    readonly property int launcherW: 560
    readonly property int launcherFieldH: 50
    readonly property int launcherFieldFs: 16
    readonly property int launcherItemH: 42
    readonly property int launcherAppIcon: 28
    readonly property int launcherListMax: 340

    readonly property int carouselW: 640
    readonly property int cardW: 384
    readonly property int cardH: 216
    readonly property int cardGap: 12

    // RectangularShadow draws outside item bounds; window reserves this padding around panel.
    readonly property int shadowPadX: 2
    readonly property int shadowPadTop: 2
    readonly property int shadowPadBottom: 16

    // Set false for prefers-reduced-motion equivalent: no animations.
    readonly property bool animations: true
    readonly property int tBase: animations ? 140 : 0
    readonly property int tSlow: animations ? 180 : 0
    readonly property int tLaunch: animations ? 160 : 0
    readonly property int tScan: animations ? 260 : 0
    readonly property int tWs: animations ? 180 : 0
    readonly property int cascadeStep: 12
    readonly property int cascadeMax: 10
    readonly property int easeOut: Easing.BezierSpline
    readonly property var easeCurve: [0.2, 0.8, 0.2, 1]
    readonly property int easeColor: Easing.OutCubic
}
