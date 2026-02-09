#Requires AutoHotkey v2.0
#SingleInstance Force

; ================= 配置区 =================
BaseSpeed := 6
MaxSpeed := 18
AddSpeed := 0.4

WheelBase := 1
WheelMax := 6
WheelAdd := 0.1
global IsToggleMode := false
; ==========================================

global currentSpeed := BaseSpeed
global currentWheelSpeed := WheelBase

; --- 模式切换 (Tab + Q) ---
#HotIf GetKeyState("Tab", "P")
$q:: {
    global IsToggleMode := !IsToggleMode
    if IsToggleMode {
        SoundBeep 750, 200
        SetTimer(WatchDirection, 10)
    } else {
        SoundBeep 500, 200
        if !GetKeyState("Tab", "P")
            SetTimer(WatchDirection, 0)
    }
}
#HotIf

; --- 核心控制逻辑 ---
#HotIf IsToggleMode || GetKeyState("Tab", "P")
; 点击映射
*NumpadDiv:: Click "Left"
*NumpadMult:: Click "Right"
*NumpadDot:: Click "Middle"
*Numpad0:: Click "Left"
*NumpadAdd:: Click "Right"

; 滚轮映射 (1/3/7/9) - 已经分配功能的按键不需要再单独 return
*Numpad7:: ScrollWheel("WheelUp")
*Numpad9:: ScrollWheel("WheelDown")
*Numpad1:: ScrollWheel("WheelLeft")
*Numpad3:: ScrollWheel("WheelRight")

; 屏蔽移动键本身的输入
*Numpad8:: return
*Numpad5:: return
*Numpad4:: return
*Numpad6:: return
#HotIf

; --- 滚轮加速函数 ---
ScrollWheel(direction) {
    global currentWheelSpeed
    ; 修正为 Integer()
    loop Integer(currentWheelSpeed) {
        Click direction
    }
    if (currentWheelSpeed < WheelMax)
        currentWheelSpeed += WheelAdd
}

; --- 监听触发器 ---
$Tab:: {
    if !IsToggleMode
        SetTimer(WatchDirection, 10)
    KeyWait "Tab"
    if !IsToggleMode
        SetTimer(WatchDirection, 0)
    global currentSpeed := BaseSpeed
    global currentWheelSpeed := WheelBase
    if (A_PriorKey = "Tab") {
        Send "{Tab}"
    }
}

WatchDirection() {
    global currentSpeed, currentWheelSpeed
    dx := 0, dy := 0

    if (IsToggleMode || GetKeyState("Tab", "P")) {
        u := GetKeyState("Numpad8", "P") ? 1 : 0
        d := GetKeyState("Numpad5", "P") ? 1 : 0
        l := GetKeyState("Numpad4", "P") ? 1 : 0
        r := GetKeyState("Numpad6", "P") ? 1 : 0

        dx := r - l
        dy := d - u

        if (dx != 0 || dy != 0) {
            vd := (dx != 0 && dy != 0) ? 0.7071 : 1
            moveX := dx * currentSpeed * vd
            moveY := dy * currentSpeed * vd
            DllCall("mouse_event", "UInt", 0x0001, "Int", moveX, "Int", moveY, "UInt", 0, "Ptr", 0)
            if (currentSpeed < MaxSpeed)
                currentSpeed += AddSpeed
        } else {
            currentSpeed := BaseSpeed
        }

        ; 如果没按滚轮键，重置滚轮速度
        if !GetKeyState("Numpad7", "P") && !GetKeyState("Numpad9", "P") && !GetKeyState("Numpad1", "P") && !GetKeyState(
            "Numpad3", "P")
            currentWheelSpeed := WheelBase
    }
}
