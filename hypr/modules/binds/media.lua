-- Volume, microphone, brightness and playback keys.
local quickshell = require("modules.quickshell")

-- Toggle PipeWire mute and set the ALSA Speaker switch to match. The ALSA switch
-- drives the keyboard mute LED and is what actually silences the speaker pin.
-- Card 1 is the ALC257, see /proc/asound/cards.
local function toggleMute()
    local pipe = io.popen("wpctl get-volume @DEFAULT_AUDIO_SINK@")
    local muted = pipe:read("*a"):find("MUTED") ~= nil
    pipe:close()

    hl.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ " .. (muted and "0" or "1"))
    hl.exec_cmd("amixer -c 1 -q sset Master " .. (muted and "unmute" or "mute"))
end

-- Same for the microphone: the ALSA Capture switch drives the mic mute LED.
local function toggleMicMute()
    local pipe = io.popen("wpctl get-volume @DEFAULT_AUDIO_SOURCE@")
    local muted = pipe:read("*a"):find("MUTED") ~= nil
    pipe:close()

    hl.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ " .. (muted and "0" or "1"))
    hl.exec_cmd("amixer -c 1 -q sset Capture " .. (muted and "cap" or "nocap"))
end

-- Change the brightness, then tell the Quickshell brightness indicator the new state.
-- `brightnessctl -m ... set` prints the new state (device,class,value,percent,max); it goes out in
-- the event so Quickshell does not have to read it again. The command is run synchronously on
-- purpose: an exec_cmd would return before the change happened. Keep the event name in sync with
-- the Connections in quickshell/components/Brightness.qml.
local function changeBrightness(step)
    return function()
        local pipe = io.popen("brightnessctl -m -c backlight -e4 -n2 set " .. step)
        local state = pipe:read("*l")
        pipe:close()
        if state then
            quickshell.emit("brightness:" .. state)
        end
    end
end

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        toggleMute, { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     toggleMicMute, { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  changeBrightness("5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",changeBrightness("5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
