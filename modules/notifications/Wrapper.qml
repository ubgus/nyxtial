import QtQuick
import qs.components

Item {
    id: root

    required property ScreenState screenState
    required property bool fullscreen
    required property Item sidebarPanel
    property alias osdPanel: content.osdPanel
    property alias sessionPanel: content.sessionPanel
    property alias utilitiesPanel: content.utilitiesPanel
    property Item host
    readonly property alias content: content

    visible: height > 0
    anchors.topMargin: content.nonAnimHeight > 0 ? 0 : -5
    implicitWidth: Math.max(sidebarPanel.width, content.implicitWidth)
    implicitHeight: content.implicitHeight

    Content {
        id: content

        parent: root.host ?? root
        anchors.topMargin: -root.anchors.topMargin
        screenState: root.screenState
        fullscreen: root.fullscreen
    }

    Behavior on anchors.topMargin {
        Anim {}
    }
}
