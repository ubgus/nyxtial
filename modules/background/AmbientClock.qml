pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import Caelestia.I18n
import Caelestia.Multimedia
import Caelestia.Scheme
import Caelestia.Services
import qs.components
import qs.services
import qs.utils

Item {
    id: root

    readonly property real clockScale: Config.background.desktopClock.scale
    readonly property bool showResources: Config.background.desktopClock.showResources
    readonly property string position: Config.background.desktopClock.position
    readonly property string ambientFont: Config.background.desktopClock.ambientFont || "Oxanium"
    readonly property var bundledFonts: ({
            "Oxanium": "ambient-clock-fonts/Oxanium.ttf",
            "Dela Gothic One": "ambient-clock-fonts/DelaGothicOne.ttf",
            "Rubik Glitch": "ambient-clock-fonts/RubikGlitch.ttf",
            "Rampart One": "ambient-clock-fonts/RampartOne.ttf",
            "Yuji Boku": "ambient-clock-fonts/YujiBoku.ttf"
        })
    readonly property string bundledFontSource: Object.prototype.hasOwnProperty.call(bundledFonts, ambientFont) ? bundledFonts[ambientFont] : ""
    readonly property int alignment: position.endsWith("-left") ? Qt.AlignLeft : position.endsWith("-right") ? Qt.AlignRight : Qt.AlignHCenter
    readonly property bool brightBackground: analyser.luminance > 0.52
    readonly property bool darkText: brightBackground !== Config.background.desktopClock.invertColors
    readonly property color accent: Colours.palette.primary
    readonly property color textColour: Qt.hsla(accent.hslHue, Math.min(accent.hslSaturation, 0.30), darkText ? 0.13 : 0.93, 0.96)
    readonly property color dateColour: Qt.alpha(textColour, 0.9)
    readonly property color haloColour: darkText ? "white" : "black"
    readonly property font clockFont: Tokens.font.clock.family(ambientFontLoader.name || ambientFont).size(Tokens.font.headline.medium.pointSize * 3 * clockScale).weight(Font.Medium).build()
    readonly property font dateFont: Tokens.font.clock.size(Tokens.font.title.medium.pointSize * 0.9 * clockScale).build()
    readonly property font amPmFont: Tokens.font.clock.size(Tokens.font.title.medium.pointSize * 0.8 * clockScale).weight(Font.Medium).build()
    readonly property font resourceFont: Tokens.font.body.builders.small.scale(clockScale).build()
    readonly property bool haloEnabled: Config.background.desktopClock.shadow.enabled

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    ColumnLayout {
        id: layout

        anchors.centerIn: parent
        spacing: Tokens.spacing.small * root.clockScale

        layer.enabled: root.haloEnabled
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: root.haloColour
            shadowHorizontalOffset: 0
            shadowVerticalOffset: 1
            shadowOpacity: Config.background.desktopClock.shadow.opacity
            shadowBlur: Config.background.desktopClock.shadow.blur
        }

        RowLayout {
            Layout.alignment: root.alignment
            spacing: Tokens.spacing.extraSmall * root.clockScale

            RowLayout {
                spacing: 0

                StyledText {
                    Layout.preferredWidth: digitMetrics.width
                    horizontalAlignment: Text.AlignRight
                    text: Time.hourStr
                    font: root.clockFont
                    color: root.textColour
                }

                StyledText {
                    text: ":"
                    font: root.clockFont
                    color: root.dateColour
                }

                StyledText {
                    Layout.preferredWidth: digitMetrics.width
                    horizontalAlignment: root.alignment === Qt.AlignRight ? Text.AlignRight : Text.AlignLeft
                    text: Time.minuteStr
                    font: root.clockFont
                    color: root.textColour
                }
            }

            Loader {
                Layout.alignment: Qt.AlignTop
                Layout.topMargin: Tokens.spacing.small * root.clockScale
                Layout.preferredWidth: Math.max(amMetrics.width, pmMetrics.width)

                asynchronous: true
                active: Units.twelveHourClock
                visible: active

                sourceComponent: StyledText {
                    horizontalAlignment: Text.AlignHCenter
                    text: Time.amPmStr
                    font: root.amPmFont
                    color: root.dateColour
                }
            }
        }

        StyledText {
            Layout.alignment: root.alignment
            text: Time.date.toLocaleDateString(Tr.locale, Locale.LongFormat)
            font: root.dateFont
            color: root.dateColour
        }

        Loader {
            Layout.alignment: root.alignment
            Layout.topMargin: Tokens.spacing.extraSmall * root.clockScale
            Layout.preferredWidth: resourceMetrics.width

            asynchronous: true
            active: root.showResources
            visible: active

            sourceComponent: Item {
                implicitWidth: resourceMetrics.width
                implicitHeight: resourceLabel.implicitHeight

                ServiceRef {
                    service: Cpu
                }

                ServiceRef {
                    service: Memory
                }

                StyledText {
                    id: resourceLabel

                    anchors.centerIn: parent
                    width: resourceMetrics.width
                    horizontalAlignment: root.alignment
                    text: Tr.tr("CPU %1 · Memory %2").arg(Strings.percentOne(Cpu.percentage)).arg(Strings.percentOne(Memory.percentage))
                    font: root.resourceFont
                    color: root.textColour
                    style: root.haloEnabled ? Text.Outline : Text.Normal
                    styleColor: Qt.alpha(root.haloColour, 0.8)
                }
            }
        }
    }

    VisualAnalyser {
        id: analyser

        source: Wallpapers.current
    }

    FontLoader {
        id: ambientFontLoader

        source: root.bundledFontSource ? Quickshell.shellPath(`assets/${root.bundledFontSource}`) : ""
    }

    TextMetrics {
        id: digitMetrics

        font: root.clockFont
        text: "88"
    }

    TextMetrics {
        id: amMetrics

        font: root.amPmFont
        text: "AM"
    }

    TextMetrics {
        id: pmMetrics

        font: root.amPmFont
        text: "PM"
    }

    TextMetrics {
        id: resourceMetrics

        font: root.resourceFont
        text: Tr.tr("CPU %1 · Memory %2").arg(Strings.percentOne(1)).arg(Strings.percentOne(1))
    }
}
