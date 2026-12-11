pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.Notifications
import Caelestia.Components
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.components.effects
import qs.services
import qs.utils

StyledRect {
    id: root

    required property NotifData modelData
    readonly property bool hasImage: modelData.image.length > 0
    readonly property bool hasAppIcon: modelData.appIcon.length > 0
    readonly property int bodyTextFormat: /[<*_`#\[\]]/.test(modelData.body) ? Text.MarkdownText : Text.PlainText
    readonly property bool ribbon: PopupAppearance.ribbon(Config.notifs)
    readonly property bool critical: modelData.urgency === NotificationUrgency.Critical
    readonly property bool low: modelData.urgency === NotificationUrgency.Low
    readonly property bool showImage: root.hasImage && (!root.ribbon || root.expanded)
    readonly property bool showAppLabel: root.ribbon || root.expanded
    readonly property bool frosted: PopupAppearance.frosted(Config.notifs)
    // The popup surface sets its own blur cutoff.
    readonly property real ribbonOpacity: PopupAppearance.opacity(Config.notifs)
    readonly property color accent: root.critical ? Colours.palette.m3error : Colours.palette.m3primary
    readonly property color secondaryTextColour: root.frosted && Colours.light ? Qt.tint(Colours.palette.m3onSurfaceVariant, Qt.alpha(Colours.palette.m3onSurface, 0.85)) : Colours.palette.m3onSurfaceVariant
    readonly property color actionColour: root.ribbon ? Qt.tint(Colours.palette.m3surfaceContainerHighest, Qt.alpha(Colours.palette.m3onSurface, Colours.light ? 0.1 : 0.04)) : root.critical ? Colours.palette.m3secondary : Colours.layer(Colours.palette.m3surfaceContainerHighest, 2)
    readonly property color actionOnColour: !root.ribbon && root.critical ? Colours.palette.m3onSecondary : Colours.palette.m3onSurfaceVariant
    readonly property color iconColour: root.critical ? Colours.palette.m3error : root.ribbon || root.low ? Colours.layer(Colours.palette.m3surfaceContainerHighest, 2) : Colours.palette.m3secondaryContainer
    readonly property color iconOnColour: root.critical ? Colours.palette.m3onError : root.ribbon || root.low ? Colours.palette.m3onSurface : Colours.palette.m3onSecondaryContainer
    readonly property int nonAnimHeight: {
        const header = root.showAppLabel ? appName.implicitHeight + Tokens.spacing.extraSmall * 2 : 0;
        const bodyHeight = root.expanded ? body.height + actions.height + actions.anchors.topMargin : bodyPreview.implicitHeight;
        const textHeight = header + summary.implicitHeight + bodyHeight;
        return (root.ribbon ? Math.max(image.height, textHeight) : textHeight) + inner.anchors.margins * 2;
    }
    property bool expanded: Config.notifs.openExpanded

    color: root.ribbon ? Qt.alpha(Colours.palette.m3surfaceContainerHigh, ribbonOpacity) : root.critical ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainer
    radius: root.ribbon ? Tokens.rounding.largeIncreased : Tokens.rounding.large
    border.width: root.frosted ? 1 : 0
    border.color: Qt.alpha(Colours.palette.m3onSurface, root.frosted ? (Colours.light ? 0.24 : 0.28) : Colours.light ? 0.14 : 0.18)

    implicitHeight: inner.implicitHeight

    x: implicitWidth
    Component.onCompleted: {
        x = 0;
        modelData.lock(this);
    }
    Component.onDestruction: modelData.unlock(this)

    Behavior on x {
        Anim {
            easing: Tokens.anim.emphasizedDecel
        }
    }

    Rectangle {
        id: glassEdges

        visible: root.frosted
        anchors.fill: parent
        anchors.margins: root.border.width
        radius: Math.max(0, root.radius - root.border.width)

        // Keep the edge treatment inside the card so the gaps stay clear.
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Qt.alpha("white", Colours.light ? 0.85 : 0.64)
            }
            GradientStop {
                position: Math.min(0.12, 2 / Math.max(1, glassEdges.height))
                color: Qt.alpha("white", Colours.light ? 0.49 : 0.34)
            }
            GradientStop {
                position: Math.min(0.4, 7 / Math.max(1, glassEdges.height))
                color: Qt.alpha("white", 0)
            }
            GradientStop {
                position: Math.max(0.6, 1 - 11 / Math.max(1, glassEdges.height))
                color: Qt.alpha("black", 0)
            }
            GradientStop {
                position: 1
                color: Qt.alpha("black", Colours.light ? 0.22 : 0.35)
            }
        }
    }

    Rectangle {
        visible: root.ribbon
        anchors.left: parent.left
        anchors.leftMargin: Tokens.spacing.extraSmall
        anchors.top: parent.top
        anchors.topMargin: Tokens.padding.large
        width: 4
        height: Math.max(0, Math.min(parent.height - Tokens.spacing.medium * 2, Tokens.font.title.medium.pointSize * 2))
        radius: width / 2
        color: root.accent
    }

    MouseArea {
        property int startY

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.expanded && body.hoveredLink ? Qt.PointingHandCursor : pressed ? Qt.ClosedHandCursor : undefined
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        preventStealing: true

        onEntered: root.modelData.timer.stop()
        onExited: {
            if (!pressed)
                root.modelData.timer.start();
        }

        drag.target: parent
        drag.axis: Drag.XAxis

        onPressed: event => {
            root.modelData.timer.stop();
            startY = event.y;
            if (event.button === Qt.MiddleButton)
                root.modelData.close();
        }
        onReleased: event => {
            if (!containsMouse)
                root.modelData.timer.start();

            if (Math.abs(root.x) < root.implicitWidth * Config.notifs.clearThreshold)
                root.x = 0;
            else
                root.modelData.popup = false;
        }
        onPositionChanged: event => {
            if (pressed) {
                const diffY = event.y - startY;
                if (Math.abs(diffY) > Config.notifs.expandThreshold)
                    root.expanded = diffY > 0;
            }
        }
        onClicked: event => {
            if (!GlobalConfig.notifs.actionOnClick || event.button !== Qt.LeftButton)
                return;

            const actions = root.modelData.actions;
            if (actions.length === 1)
                actions[0].invoke();
        }

        Item {
            id: inner

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: root.ribbon ? Tokens.padding.small : Tokens.padding.medium
            anchors.leftMargin: root.ribbon ? Tokens.padding.large : anchors.margins

            implicitHeight: root.nonAnimHeight

            Behavior on implicitHeight {
                Anim {}
            }

            Loader {
                id: image

                asynchronous: true
                active: root.showImage

                anchors.left: parent.left
                anchors.top: parent.top
                width: TokenConfig.sizes.notifs.image
                height: TokenConfig.sizes.notifs.image
                visible: root.showImage || root.hasAppIcon

                sourceComponent: ClipRect {
                    radius: Tokens.rounding.full
                    color: root.iconColour
                    implicitWidth: TokenConfig.sizes.notifs.image
                    implicitHeight: TokenConfig.sizes.notifs.image

                    Image {
                        anchors.fill: parent
                        source: Qt.resolvedUrl(root.modelData.image)
                        fillMode: Image.PreserveAspectCrop
                        sourceSize: {
                            const size = TokenConfig.sizes.notifs.image * ((QsWindow.window as QsWindow)?.devicePixelRatio ?? 1);
                            return Qt.size(size, size);
                        }
                        cache: false
                        asynchronous: true
                    }
                }
            }

            Loader {
                id: appIcon

                asynchronous: true
                active: root.hasAppIcon || !root.showImage

                anchors.horizontalCenter: root.showImage ? undefined : image.horizontalCenter
                anchors.verticalCenter: root.showImage ? undefined : image.verticalCenter
                anchors.right: root.showImage ? image.right : undefined
                anchors.bottom: root.showImage ? image.bottom : undefined

                sourceComponent: StyledRect {
                    radius: Tokens.rounding.full
                    color: root.iconColour
                    implicitWidth: root.showImage ? Tokens.sizes.notifs.badge : TokenConfig.sizes.notifs.image
                    implicitHeight: root.showImage ? Tokens.sizes.notifs.badge : TokenConfig.sizes.notifs.image

                    Loader {
                        id: icon

                        asynchronous: true
                        active: root.hasAppIcon

                        anchors.centerIn: parent

                        width: Math.round(parent.width * 0.6)
                        height: Math.round(parent.width * 0.6)

                        sourceComponent: ColouredIcon {
                            anchors.fill: parent
                            source: Quickshell.iconPath(root.modelData.appIcon)
                            colour: root.iconOnColour
                            layer.enabled: root.modelData.appIcon.endsWith("symbolic")
                        }
                    }

                    Loader {
                        asynchronous: true
                        active: !root.hasAppIcon
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 1

                        sourceComponent: MaterialIcon {
                            text: Icons.getNotifIcon(root.modelData.summary, root.modelData.urgency)
                            color: root.iconOnColour
                            fontStyle: Tokens.font.icon.medium
                        }
                    }
                }
            }

            Shape {
                id: progressIndicator

                anchors.centerIn: appIcon
                width: appIcon.implicitWidth + progressShape.strokeWidth * 2
                height: appIcon.implicitHeight + progressShape.strokeWidth * 2
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    id: progressShape

                    capStyle: ShapePath.RoundCap
                    fillColor: "transparent"
                    strokeWidth: 2
                    strokeColor: root.ribbon ? root.accent : Colours.palette.m3primary

                    PathAngleArc {
                        id: progressArc

                        radiusX: progressIndicator.width / 2 - root.Tokens.padding.extraSmall / 2
                        centerX: progressIndicator.width / 2
                        radiusY: progressIndicator.height / 2 - root.Tokens.padding.extraSmall / 2
                        centerY: progressIndicator.height / 2

                        startAngle: -90
                        sweepAngle: ((root.modelData.hints?.value ?? 0) / 100) * 360

                        Behavior on sweepAngle {
                            Anim {
                                easing: Tokens.anim.emphasizedDecel
                            }
                        }
                    }
                }
            }

            StyledRect {
                id: warningBadge

                visible: root.ribbon && root.critical
                anchors.top: image.top
                anchors.right: image.right
                anchors.topMargin: -Tokens.spacing.extraSmall
                implicitWidth: Tokens.sizes.notifs.badge
                implicitHeight: Tokens.sizes.notifs.badge
                radius: Tokens.rounding.full
                color: Colours.palette.m3errorContainer
                z: 2
                Accessible.name: Tr.tr("Critical notification")
                Accessible.role: Accessible.StaticText

                MaterialIcon {
                    anchors.centerIn: parent
                    text: "warning"
                    color: Colours.palette.m3onErrorContainer
                    fontStyle: Tokens.font.icon.small
                }
            }

            StyledText {
                id: appName

                anchors.top: parent.top
                anchors.left: image.right
                anchors.leftMargin: root.ribbon ? Tokens.spacing.small : Tokens.spacing.medium

                animate: true
                text: appNameMetrics.elidedText
                maximumLineCount: 1
                color: root.secondaryTextColour
                font: root.ribbon ? Tokens.font.label.small : Tokens.font.label.medium

                opacity: root.showAppLabel ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            TextMetrics {
                id: appNameMetrics

                text: root.modelData.appName
                font: appName.font
                elide: Text.ElideRight
                elideWidth: expandBtn.x - time.width - timeSep.width - summary.x - root.Tokens.spacing.small * 3
            }

            StyledText {
                id: summary

                anchors.top: parent.top
                anchors.left: image.right
                anchors.leftMargin: root.ribbon ? Tokens.spacing.small : Tokens.spacing.medium

                animate: true
                text: root.ribbon && root.expanded ? root.modelData.summary : summaryMetrics.elidedText
                maximumLineCount: 1
                width: root.ribbon ? bodyPreview.width : implicitWidth
                height: implicitHeight
                wrapMode: root.ribbon && root.expanded ? Text.WrapAtWordBoundaryOrAnywhere : Text.NoWrap
                elide: root.ribbon ? Text.ElideRight : Text.ElideNone
                font: root.ribbon ? Tokens.font.title.small : Tokens.font.body.small

                states: State {
                    name: "withAppLabel"
                    when: root.showAppLabel

                    PropertyChanges {
                        summary.maximumLineCount: root.expanded ? (root.ribbon ? 3 : undefined) : 1
                        summary.anchors.topMargin: root.Tokens.spacing.extraSmall
                        bodyPreview.anchors.topMargin: root.Tokens.spacing.extraSmall
                        body.anchors.topMargin: root.Tokens.spacing.extraSmall
                    }

                    AnchorChanges {
                        target: summary
                        anchors.top: appName.bottom
                    }
                }

                transitions: Transition {
                    PropertyAction {
                        target: summary
                        property: "maximumLineCount"
                    }
                    Anim {
                        property: "topMargin"
                    }
                    AnchorAnim {}
                }

                Behavior on height {
                    Anim {}
                }
            }

            TextMetrics {
                id: summaryMetrics

                text: root.modelData.summary
                font: summary.font
                elide: Text.ElideRight
                elideWidth: root.ribbon ? bodyPreview.width : expandBtn.x - time.width - timeSep.width - summary.x - root.Tokens.spacing.small * 3
            }

            StyledText {
                id: timeSep

                anchors.top: parent.top
                anchors.left: summary.right
                anchors.leftMargin: Tokens.spacing.small

                text: "•"
                color: root.secondaryTextColour
                font: Tokens.font.body.small

                states: State {
                    name: "besideApp"
                    when: root.expanded || root.ribbon

                    AnchorChanges {
                        target: timeSep
                        anchors.left: appName.right
                    }
                }

                transitions: Transition {
                    AnchorAnim {}
                }
            }

            StyledText {
                id: time

                anchors.top: parent.top
                anchors.left: timeSep.right
                anchors.leftMargin: Tokens.spacing.small

                animate: true
                horizontalAlignment: Text.AlignLeft
                text: root.modelData.timeStr
                color: root.secondaryTextColour
                font: Tokens.font.body.small
            }

            Item {
                id: expandBtn

                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: -Tokens.padding.extraSmall

                implicitWidth: expandIcon.implicitHeight
                implicitHeight: expandIcon.implicitHeight

                StateLayer {
                    radius: Tokens.rounding.full
                    color: root.critical && !root.ribbon ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                    Accessible.role: Accessible.Button
                    Accessible.name: root.expanded ? Tr.tr("Collapse notification") : Tr.tr("Expand notification")
                    Accessible.onPressAction: root.expanded = !root.expanded
                    onClicked: root.expanded = !root.expanded
                }

                MaterialIcon {
                    id: expandIcon

                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: root.expanded ? -1 : 1
                    text: "expand_more"
                    fontStyle: Tokens.font.icon.medium
                    rotation: root.expanded ? 180 : 0

                    Behavior on anchors.verticalCenterOffset {
                        Anim {}
                    }

                    Behavior on rotation {
                        Anim {}
                    }
                }
            }

            StyledText {
                id: bodyPreview

                anchors.left: summary.left
                anchors.right: expandBtn.left
                anchors.top: summary.bottom
                anchors.rightMargin: Tokens.spacing.small

                animate: true
                textFormat: root.bodyTextFormat
                text: bodyPreviewMetrics.elidedText
                maximumLineCount: root.ribbon ? 1 : undefined
                color: root.secondaryTextColour
                font: Tokens.font.body.small

                opacity: root.expanded ? 0 : 1

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            TextMetrics {
                id: bodyPreviewMetrics

                text: root.ribbon ? root.modelData.body.replace(/\s+/g, " ").trim() : root.modelData.body
                font: bodyPreview.font
                elide: Text.ElideRight
                elideWidth: bodyPreview.width
            }

            StyledText {
                id: body

                anchors.left: summary.left
                anchors.right: expandBtn.left
                anchors.top: summary.bottom
                anchors.rightMargin: Tokens.spacing.small

                animate: true
                textFormat: root.bodyTextFormat
                text: root.modelData.body
                color: root.secondaryTextColour
                font: Tokens.font.body.small
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                height: text ? implicitHeight : 0

                onLinkActivated: link => {
                    if (!root.expanded)
                        return;

                    Qt.openUrlExternally(link);
                    root.modelData.popup = false;
                }

                opacity: root.expanded ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }
            }

            ButtonRow {
                id: actions

                anchors.left: body.left
                anchors.right: body.right
                anchors.top: body.bottom
                anchors.topMargin: Tokens.spacing.small

                spacing: Tokens.spacing.extraSmall
                opacity: root.expanded ? 1 : 0

                Behavior on opacity {
                    Anim {
                        type: Anim.DefaultEffects
                    }
                }

                IconButton {
                    isRound: true
                    shapeMorph: true
                    fillWidth: root.modelData.actions.length === 0
                    inactiveColour: root.actionColour
                    inactiveOnColour: root.actionOnColour
                    icon: "close"
                    padding: Tokens.padding.extraSmall
                    onClicked: root.modelData.close()
                }

                Repeater {
                    model: root.modelData.actions

                    TextButton {
                        required property var modelData

                        isRound: true
                        shapeMorph: true
                        fillWidth: true
                        inactiveColour: root.actionColour
                        inactiveOnColour: root.actionOnColour
                        text: modelData.text
                        onClicked: modelData.invoke()

                        label.horizontalAlignment: Text.AlignHCenter
                        label.anchors.left: left
                        label.anchors.right: right
                        label.anchors.verticalCenter: verticalCenter
                        label.anchors.centerIn: undefined
                        label.anchors.margins: Tokens.padding.medium
                        label.elide: Text.ElideRight
                    }
                }

                IconButton {
                    isRound: true
                    shapeMorph: true
                    fillWidth: root.modelData.actions.length === 0
                    inactiveColour: root.actionColour
                    inactiveOnColour: root.actionOnColour
                    icon: copyTimer.running ? "inventory" : "content_copy"
                    padding: Tokens.padding.extraSmall
                    onClicked: {
                        Quickshell.clipboardText = root.modelData.body;
                        copyTimer.restart();
                    }
                    label.animate: true

                    Timer {
                        id: copyTimer

                        interval: 3000
                    }
                }
            }
        }
    }
}
