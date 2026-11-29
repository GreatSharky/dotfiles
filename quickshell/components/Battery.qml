import Quickshell.Services.UPower
import QtQuick

Indicator {
    id: battery
    readonly property UPowerDevice powerinfo: UPower.displayDevice
    readonly property var levelGlyphs: [
        { min: 0,   glyph: "󰁺" },
        { min: 0.2, glyph: "󰁼" },
        { min: 0.4, glyph: "󰁾" },
        { min: 0.6, glyph: "󰂁" },
        { min: 0.8, glyph: "󰁹" }
    ]
    readonly property string chargingGlyph: "󰂄"
    readonly property var charging: powerinfo.state == UPowerDeviceState.Charging || powerinfo.state == UPowerDeviceState.FullyCharged
    // Blink while the battery is low and not charging. The condition keeps its binding; only
    // the blink phase is assigned by the timer, so the color follows the charger at once.
    readonly property bool shouldBlink: powerinfo.percentage < 0.10 && !charging
    property bool blinkOn: false

    visible: powerinfo.isLaptopBattery
    icon: charging ? chargingGlyph : Functions.levelGlyph(powerinfo.percentage, levelGlyphs)
    percent: powerinfo.percentage * 100
    color: shouldBlink && blinkOn ? Theme.bad : Theme.offWhite

    // Blinks faster as the battery drains.
    Timer {
        running: battery.shouldBlink
        interval: Math.max(200, 10000 * battery.powerinfo.percentage)
        repeat: true
        onTriggered: battery.blinkOn = !battery.blinkOn
    }
}
