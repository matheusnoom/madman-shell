import QtQuick

// Shared open animation: blocks fade in and rise with a short stagger.
// Callers collect their own block list; preserveTransform keeps any
// transform a block already has, otherwise it is replaced.
Item {
    id: animator

    Component {
        id: fadeAnim
        NumberAnimation {
            duration: Tokens.tBase
            easing.type: Tokens.easeOut
            easing.bezierCurve: Tokens.easeCurve
        }
    }

    Component {
        id: delayTimer
        Timer {
            repeat: false
        }
    }

    Component {
        id: moveTransform
        Translate {
            y: 4
        }
    }

    function play(blocks, preserveTransform) {
        if (!Tokens.animations)
            return;
        for (let i = 0; i < blocks.length; i++) {
            const block = blocks[i];
            if (!block || block.opacity === undefined)
                continue;

            const move = moveTransform.createObject(block);
            if (preserveTransform) {
                const current = Array.isArray(block.transform) ? block.transform.slice() : (block.transform ? [block.transform] : []);
                block.transform = current.concat([move]);
            } else {
                block.transform = [move];
            }
            block.opacity = 0;

            const fade = fadeAnim.createObject(block);
            fade.target = block;
            fade.property = "opacity";
            fade.from = 0;
            fade.to = 1;

            const rise = fadeAnim.createObject(block);
            rise.target = move;
            rise.property = "y";
            rise.from = 4;
            rise.to = 0;

            const delay = Math.min(i, Tokens.cascadeMax) * Tokens.cascadeStep;
            if (delay <= 0) {
                fade.start();
                rise.start();
                continue;
            }
            const wait = delayTimer.createObject(block);
            wait.interval = delay;
            wait.triggered.connect(() => {
                fade.start();
                rise.start();
                wait.destroy();
            });
            wait.start();
        }
    }
}
