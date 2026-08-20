/*
 * # Ledgerbound Copay
 *
 * An AutoHotkey script with a collection of quality-of-life tweaks for
 * Ledgerbound with the goal of reducing the amount of hand movement required
 * for common actions when using mouse and keyboard.
 *
 * ## Features
 * 
 * - Number keys (1, 2, 3) can be used to select dialogue options.
 * - In combat, while the radial action menu is open, QWE/ASD can be used to
 *   choose the corresponding action on the wheel
 * - While the radial action menu is not open, WASD has the effect that the
 *   arrow keys do now (you can still use the arrow keys)
 * - Spacebar is now confirm (what Enter does now). You can still use Enter if
 *   you like.
 * - Left-shift now displays attack ranges and health bars (what Spacebar used
 *   to do)
 * - I dunno what Shift used to do, but Left-control does it now (I saw it was
 *   mapped in the game config files)
 * - Reminder that the X key is cancel. This script doesn't change it, but you might not have known that.
 * 
 * ## How to use
 * 
 * Windows-only, sorry!
 * 
 * 1. Download AutoHotkey from https://www.autohotkey.com/ and install it
 * 2. Save this file anywhere with the extension .ahk, then double-click it
 * 3. When you're done, close it from the AutoHotkey icon that appeared in your system tray (lower-right icons)
 */


#Requires AutoHotkey v2.0
CoordMode "Mouse", "Screen"
CoordMode "Pixel", "Screen"

winTitle := "ahk_exe Ledgerbound.exe"

ClickFraction(fx, fy, button := "Left") {
    WinGetClientPos &winX, &winY, &winW, &winH, winTitle
    targetX := winX + Round(winW * fx)
    targetY := winY + Round(winH * fy)
    MouseGetPos &origX, &origY
    ; Return to the initial mouse position after clicking, waiting two frames to
    ; be sure the click registers in the correct location.
    Click targetX, targetY, button
    Sleep 34
    MouseMove origX, origY, 0
}

/*
 * We want to identify the color under the pixel to detect clickable elements
 * e.g. dialogue options. Since the backgrounds are textures rather than a solid
 * color, take the average of nearby pixels.
 */
GetPixelFractionAvg(fx, fy, radius := 3) {
    WinGetClientPos &winX, &winY, &winW, &winH, winTitle
    centerX := winX + Round(winW * fx)
    centerY := winY + Round(winH * fy)

    rSum := 0, gSum := 0, bSum := 0, count := 0
    offsets := [[0,0], [-radius,0], [radius,0], [0,-radius], [0,radius]]
    Loop 5 {
        dx := offsets[A_Index][1]
        dy := offsets[A_Index][2]
        color := PixelGetColor(centerX + dx, centerY + dy)
        hex := Format("{:06X}", color)
        rSum += Integer("0x" . SubStr(hex, 1, 2))
        gSum += Integer("0x" . SubStr(hex, 3, 2))
        bSum += Integer("0x" . SubStr(hex, 5, 2))
        count += 1
    }
    avgR := Round(rSum / count)
    avgG := Round(gSum / count)
    avgB := Round(bSum / count)
    return (avgR << 16) | (avgG << 8) | avgB
}

ColorIsClose(color, targetHex, tolerance := 20) {
    color := Format("{:06X}", color)
    r1 := Integer("0x" . SubStr(color, 1, 2))
    g1 := Integer("0x" . SubStr(color, 3, 2))
    b1 := Integer("0x" . SubStr(color, 5, 2))

    targetHex := Format("{:06X}", targetHex)
    r2 := Integer("0x" . SubStr(targetHex, 1, 2))
    g2 := Integer("0x" . SubStr(targetHex, 3, 2))
    b2 := Integer("0x" . SubStr(targetHex, 5, 2))

    return Abs(r1-r2) <= tolerance && Abs(g1-g2) <= tolerance && Abs(b1-b2) <= tolerance
}

PassThrough(key) {
    Send "{Blind}{" . key . "}"
}

SelectOption(n) {
    ; Dialogue options appear at different locations depending on how many there
    ; are, so detect which layout is present before clicking.

    parchment := 0xE8D6A0
    keys := ["1", "2", "3"]

    threeOptionY := [0.17, 0.32, 0.47]
    twoOptionY := [0.25, 0.4]
    oneOptionY := [0.32]

    checkA := GetPixelFractionAvg(0.22, 0.17)
    if ColorIsClose(checkA, parchment) {
        ClickFraction(0.5, threeOptionY[n])
        return
    }

    checkB := GetPixelFractionAvg(0.22, 0.25)
    if ColorIsClose(checkB, parchment) {
        if (n <= 2) {
            ClickFraction(0.5, twoOptionY[n])
            return
        }
        PassThrough(keys[n])
        return
    }

    ; As far as I've seen, there's only one dialogue with only one option, but
    ; we'll be sure to handle it!
    checkC := GetPixelFractionAvg(0.22, 0.32)
    if ColorIsClose(checkC, parchment) {
        if (n == 1) {
            ClickFraction(0.5, oneOptionY[n])
            return
        }
        PassThrough(keys[n])
        return
    }

    PassThrough(keys[n])
}

SelectByColor(key, fx, fy, color1, color2) {
    checked := GetPixelFractionAvg(fx, fy)
    if ColorIsClose(checked, color1) || ColorIsClose(checked, color2) {
        ClickFraction(fx, fy)
        return
    }

    PassThrough(key)
}

/*
 * Problem: we want WASD to choose radial buttons if the radial menu is open,
 * but act like arrow keys otherwise. The naive remapping approach would only
 * tap the arrow key when a WASD key is held, so we need to track the key
 * down/up state for these keys.
 */
activeKeys := Map()

TestColorOrArrow(key, fx, fy, color1, color2, arrowKey) {
    global activeKeys
    if activeKeys.Has(key) && activeKeys[key] != ""
        return  ; already handled this physical press; ignore auto-repeat

    checked := GetPixelFractionAvg(fx, fy)
    if ColorIsClose(checked, color1) || ColorIsClose(checked, color2) {
        ClickFraction(fx, fy)
        activeKeys[key] := "click"
    } else {
        Send "{Blind}{" . arrowKey . " down}"
        activeKeys[key] := "arrow:" . arrowKey
    }
}

ReleaseTestKey(key) {
    global activeKeys
    if activeKeys.Has(key) && activeKeys[key] != "" {
        mode := activeKeys[key]
        if InStr(mode, "arrow:") = 1 {
            arrowKey := SubStr(mode, 7)
            Send "{Blind}{" . arrowKey . " up}"
        }
        activeKeys[key] := ""
    }
}

#HotIf WinActive("ahk_exe Ledgerbound.exe")

1::SelectOption(1)
2::SelectOption(2)
3::SelectOption(3)

upperColor1 := 0xDBC899
upperColor2 := 0xF5E6BC

lowerColor1 := 0xB4A8D4
lowerColor2 := 0xD2C8F2

radialLeftX := 0.44
radialMidX := 0.52
radialRightX := 1 - radialLeftX

radialUpDiagY := 0.39
radialTopY := 0.35
radialDownDiagY := 1 - radialUpDiagY
radialDownY := 1 - radialTopY


q::SelectByColor("q", radialLeftX, radialUpDiagY, upperColor1, upperColor2)
e::SelectByColor("e", radialRightX, radialUpDiagY, upperColor1, upperColor2)

w::TestColorOrArrow("w", radialMidX, radialTopY, upperColor1, upperColor2, "Up")
w Up::ReleaseTestKey("w")

a::TestColorOrArrow("a", radialLeftX, radialDownDiagY, lowerColor1, lowerColor2, "Left")
a Up::ReleaseTestKey("a")

s::TestColorOrArrow("s", radialMidX, radialDownY, lowerColor1, lowerColor2, "Down")
s Up::ReleaseTestKey("s")

d::TestColorOrArrow("d", radialRightX, radialDownDiagY, lowerColor1, lowerColor2, "Right")
d Up::ReleaseTestKey("d")

Space::Enter
LShift::Space
LControl::Shift

#HotIf
