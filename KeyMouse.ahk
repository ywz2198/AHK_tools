#Requires AutoHotkey v2.0
#SingleInstance Force

; ================= 配置区 =================
BaseSpeed := 7      ; 初始速度（稍微调快了点，起步更利索）
MaxSpeed := 20      ; 最高速度
Acceleration := 1.02 ; 加速倍率
; ==========================================

global currentSpeed := BaseSpeed

; --- 核心控制逻辑 ---

; 只有当按住 Tab 时，激活小键盘的鼠标映射
#HotIf GetKeyState("Tab", "P")
; 屏蔽并重新映射点击键
*NumpadDiv:: Click "Left"    ; [/] 左键
*NumpadMult:: Click "Right"   ; [*] 右键
*NumpadDot:: Click "Middle"  ; [.] 中键
*Numpad7:: Click "WheelUp"
*Numpad9:: Click "WheelDown"
*Numpad0:: Click "Left"    ; [0] 也可以左键，方便大拇指
*NumpadAdd:: Click "Right"   ; [+] 也可以右键
*NumpadEnter:: Click "Left"

; 屏蔽移动键本身的输入，防止移动时打出一串数字
*Numpad8:: return
*Numpad5:: return
*Numpad4:: return
*Numpad6:: return
#HotIf

; --- 鼠标移动循环 ---

$Tab:: {
    ; 开启方向监测循环
    SetTimer(WatchDirection, 10)

    ; 等待 Tab 松开
    KeyWait "Tab"

    ; 停止循环并重置速度
    SetTimer(WatchDirection, 0)
    global currentSpeed := BaseSpeed

    ; 如果只是轻点了一下 Tab，依然发送 Tab 原有功能（比如激活菜单）
    if (A_PriorKey = "Tab") {
        Send "{Tab}"
    }
}

WatchDirection() {
    global currentSpeed
    dx := 0
    dy := 0

    ; 只有按住 Tab 时才检测方向键
    if GetKeyState("Tab", "P") {
        up := GetKeyState("Numpad8", "P") ? 1 : 0
        down := GetKeyState("Numpad5", "P") ? 1 : 0
        left := GetKeyState("Numpad4", "P") ? 1 : 0
        right := GetKeyState("Numpad6", "P") ? 1 : 0

        dx := right - left
        dy := down - up

        if (dx != 0 || dy != 0) {
            moveX := dx * currentSpeed
            moveY := dy * currentSpeed

            ; 调用系统底层移动
            DllCall("mouse_event", "UInt", 0x0001, "Int", moveX, "Int", moveY, "UInt", 0, "Ptr", 0)

            ; 丝滑加速
            if (currentSpeed < MaxSpeed)
                currentSpeed *= Acceleration
        } else {
            currentSpeed := BaseSpeed
        }
    }
}
