pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.Models
import Caelestia.Scheme
import qs.components
import qs.services

StyledRect {
    id: root

    required property NotifGroup group
    required property Flickable container
    required property bool expanded
    property bool expandable: true
    property int baseSurface: 0
    property int baseLayer: baseSurface

    property bool ribbon: false
    readonly property bool frosted: ribbon && PopupAppearance.frosted(Config.notifs)
    readonly property real ribbonOpacity: PopupAppearance.opacity(Config.notifs)
    readonly property color accent: group.urgency === NotifData.Critical ? Colours.palette.error : Colours.palette.primary
    readonly property real cardPadding: ribbon ? Tokens.padding.small : Tokens.padding.medium
    readonly property list<var> notifs: [...group.notifs]
    readonly property bool single: notifs.length === 1
    readonly property alias rowPressed: notifList.rowPressed
    readonly property list<color> surfaces: [Colours.palette.surfaceContainer, Colours.palette.surfaceContainerHigh, Colours.palette.surfaceContainerHighest]
    readonly property int nonAnimHeight: {
        const headerHeight = header.implicitHeight + (expanded ? Tokens.spacing.extraSmall : 0);
        const columnHeight = headerHeight + notifList.layoutHeight;
        return Math.round(Math.max(TokenConfig.sizes.notifs.image, columnHeight) + root.cardPadding * 2);
    }

    signal requestExpand(expand: bool)
    signal swiped(notif: NotifData)
    signal linkActivated(notif: NotifData)

    function surface(offset: int, layer: int): color {
        return Colours.layer(surfaces[Math.min(baseSurface + offset, surfaces.length - 1)], baseLayer + layer);
    }

    Component.onCompleted: group.ref(this)

    anchors.left: parent?.left
    anchors.right: parent?.right
    implicitHeight: nonAnimHeight

    clip: true
    radius: root.ribbon ? Tokens.rounding.largeIncreased : Tokens.rounding.large
    color: root.ribbon ? Qt.alpha(Colours.palette.surfaceContainerHigh, root.ribbonOpacity) : group.urgency === NotifData.Critical && (single || !expanded) ? Colours.palette.secondaryContainer : surface(0, 1)
    border.width: root.frosted ? 1 : 0
    border.color: Qt.alpha(Colours.palette.onSurface, root.frosted ? (Colours.mode === Colours.Light ? 0.24 : 0.28) : Colours.mode === Colours.Light ? 0.14 : 0.18)

    Behavior on implicitHeight {
        Anim {}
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
                color: Qt.alpha("white", Colours.mode === Colours.Light ? 0.85 : 0.64)
            }
            GradientStop {
                position: Math.min(0.12, 2 / Math.max(1, glassEdges.height))
                color: Qt.alpha("white", Colours.mode === Colours.Light ? 0.49 : 0.34)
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
                color: Qt.alpha("black", Colours.mode === Colours.Light ? 0.22 : 0.35)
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

    RowLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: root.cardPadding
        anchors.leftMargin: root.ribbon ? Tokens.padding.large : Tokens.padding.medium

        spacing: root.ribbon ? Tokens.spacing.small : Tokens.spacing.medium

        NotifAvatar {
            ribbon: root.ribbon
            Layout.alignment: Qt.AlignLeft | Qt.AlignTop
            Layout.topMargin: root.expanded && !root.single ? header.implicitHeight + Tokens.spacing.extraSmall + Tokens.padding.extraSmall : 0
            owner: root.expanded ? root.notifs[0] ?? root.group : root.group
            image: root.expanded ? root.notifs[0]?.image ?? "" : root.ribbon ? "" : root.group.image
            icon: root.expanded ? root.notifs[0]?.appIcon ?? "" : root.group.icon
            urgency: root.expanded ? root.notifs[0]?.urgency ?? NotifData.Normal : root.group.urgency
            lowFillColour: root.surface(2, 2)
            summary: root.notifs[0]?.summary ?? ""
            progress: (root.notifs[0]?.progress ?? -1) / 100

            Behavior on Layout.topMargin {
                Anim {}
            }
        }

        Column {
            Layout.fillWidth: true
            spacing: root.expanded ? Tokens.spacing.extraSmall : 0

            Behavior on spacing {
                Anim {}
            }

            NotifGroupHeader {
                id: header

                ribbon: root.ribbon
                anchors.left: parent.left
                anchors.right: parent.right
                appName: root.group.appName
                single: root.single
                timeStr: root.notifs[0]?.timeStr ?? ""
                count: root.notifs.length
                urgency: root.group.urgency
                pillColour: root.surface(1, 2)
                expandable: root.expandable
                expanded: root.expanded
                onToggle: root.requestExpand(!root.expanded)
            }

            NotifGroupList {
                id: notifList

                ribbon: root.ribbon
                notifs: root.notifs
                expanded: root.expanded
                single: root.single
                headerHeight: header.implicitHeight
                headerTitleWidth: header.titleWidth
                expandable: root.expandable
                container: root.container
                itemColour: root.surface(1, 2)
                avatarColour: root.surface(2, 2)
                buttonColour: root.surface(2, 3)
                onRequestExpand: expand => root.requestExpand(expand)
                onSwiped: notif => root.swiped(notif)
                onLinkActivated: notif => root.linkActivated(notif)
            }
        }
    }
}
