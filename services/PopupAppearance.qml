pragma Singleton

import Quickshell
import Caelestia.Config
import Caelestia.State

Singleton {
    id: root

    readonly property bool transparencyEnabled: Tokens.transparency.enabled && Tokens.transparency.blurEnabled
    readonly property bool hasOverrides: PersistentState.popupRibbonStyle !== -1 || PersistentState.popupFrosted !== -1 || PersistentState.popupOpacity !== -1

    // The popup surface sets its own blur cutoff, so the glass can stay clear.
    readonly property real minOpacity: 0.56
    readonly property real maxOpacity: 0.99

    function ribbon(config: var): bool {
        if (PersistentState.popupRibbonStyle !== -1)
            return PersistentState.popupRibbonStyle === 1;
        return config ? config.ribbonStyle : false;
    }

    function frostAvailable(config: var): bool {
        return root.transparencyEnabled && root.ribbon(config);
    }

    function frosted(config: var): bool {
        // -1 inherits the default, which is on whenever frosting is available.
        return root.frostAvailable(config) && PersistentState.popupFrosted !== 0;
    }

    function opacity(config: var): real {
        if (!root.frosted(config))
            return 1;
        const requested = PersistentState.popupOpacity;
        return Math.max(root.minOpacity, Math.min(root.maxOpacity, requested >= 0 ? requested : root.minOpacity));
    }

    function opacityPosition(config: var): real {
        const span = root.maxOpacity - root.minOpacity;
        return span > 0 ? (root.opacity(config) - root.minOpacity) / span : 0;
    }

    function opacityFromPosition(position: real): real {
        const span = root.maxOpacity - root.minOpacity;
        const clamped = Math.max(0, Math.min(1, position));
        return span > 0 ? root.minOpacity + clamped * span : root.maxOpacity;
    }

    function reset() {
        PersistentState.popupRibbonStyle = -1;
        PersistentState.popupFrosted = -1;
        PersistentState.popupOpacity = -1;
    }
}
