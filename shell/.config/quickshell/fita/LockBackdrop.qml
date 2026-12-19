import QtQuick

// Lock background: solid void, wallpaper, veil gradient and radial light.
Item {
    id: backdrop

    property string wallpaperSource: ""

    Rectangle {
        anchors.fill: parent
        color: Tokens.cVoid
    }

    Image {
        anchors.fill: parent
        source: backdrop.wallpaperSource
        fillMode: Image.PreserveAspectCrop
        cache: false
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Tokens.cVeilTop }
            GradientStop { position: 0.34; color: Tokens.cVeilFaint }
            GradientStop { position: 0.78; color: Tokens.cVeil }
            GradientStop { position: 1.0; color: Tokens.cVeilBottom }
        }
    }

    Canvas {
        id: veilRadials
        anchors.fill: parent

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            if (width <= 0 || height <= 0)
                return;

            function radial(cx, cy, rx, ry, alpha) {
                ctx.save();
                ctx.translate(cx * width, cy * height);
                ctx.scale(rx * width, ry * height);
                const g = ctx.createRadialGradient(0, 0, 0, 0, 0, 1);
                const c = Tokens.cVoid;
                const rgb = Math.round(c.r * 255) + "," + Math.round(c.g * 255) + "," + Math.round(c.b * 255);
                g.addColorStop(0, "rgba(" + rgb + "," + alpha + ")");
                g.addColorStop(0.7, "rgba(" + rgb + ",0)");
                g.addColorStop(1, "rgba(" + rgb + ",0)");
                ctx.fillStyle = g;
                ctx.beginPath();
                ctx.arc(0, 0, 1, 0, Math.PI * 2);
                ctx.fill();
                ctx.restore();
            }

            radial(0.5, 0.64, 0.46, 0.34, 0.78);
            radial(0.5, 0.20, 0.34, 0.24, 0.66);
        }
    }
}
