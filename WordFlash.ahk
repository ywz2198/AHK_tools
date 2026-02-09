#SingleInstance Force
#Requires AutoHotkey v2.0+

; --- 配置 ---
global HotkeyString := "^Space" ; 显示/隐藏单词 (Ctrl+Alt+Q)
global DeleteHotkeyString := "^q" ; 删除当前单词 (Ctrl+Alt+D)
global WordFile := A_ScriptDir . "\words.txt"
global Words := []
global IsTooltipVisible := false
global CurrentWordLine := ""

; --- 脚本启动时自动执行 ---
LoadWords()
Hotkey(HotkeyString, ToggleWordTooltip)
Hotkey(DeleteHotkeyString, DeleteCurrentWord)
return

; --- 显示/隐藏单词的主函数 ---
ToggleWordTooltip(*) {
    if (IsTooltipVisible)
        HideAndReset()
    else
        DisplayRandomWord()
}

; --- 【新增】鼠标滚轮切换单词 (仅当单词提示框可见时生效) ---
#HotIf IsTooltipVisible  ; 这个指令让下面的热键只在 IsTooltipVisible 为 true 时才生效
WheelUp:: DisplayRandomWord()
WheelDown:: DisplayRandomWord()
Numpad0:: DisplayRandomWord()
#HotIf ; 关闭上面的上下文关联, 恢复全局热键

; --- 【重构】将显示单词的逻辑提取为独立函数, 方便复用 ---
DisplayRandomWord() {
    global IsTooltipVisible, CurrentWordLine

    randIndex := Random(1, Words.Length)
    line := Words[randIndex]
    CurrentWordLine := line

    if RegExMatch(line, "i)^(\S+)\s+\[.*?\]\s+(.*)", &match) {
        word := Trim(match[1])
        definition := Trim(match[2])
    }
    else {
        word := "格式错误"
        definition := "请检查 words.txt 中此行的格式:`n" . line
    }

    displayText := word . "`n`n" . definition

    ToolTip(displayText)
    IsTooltipVisible := true
    SetTimer(HideAndReset, -7000) ; 7秒后自动隐藏
}

; --- 删除当前单词的函数 ---
DeleteCurrentWord(*) {
    global IsTooltipVisible, CurrentWordLine, WordFile

    if not IsTooltipVisible or (CurrentWordLine = "") {
        ToolTip("没有正在显示的单词可供删除。")
        SetTimer(() => ToolTip(), -2000)
        return
    }

    lineToDelete := CurrentWordLine
    newContent := ""

    loop read, WordFile, "UTF-8" {
        if (Trim(A_LoopReadLine) != Trim(lineToDelete))
            newContent .= A_LoopReadLine . "`n"
    }

    try
    {
        ; 【修复】使用 "UTF-8" 代替 "UTF-8-RAW"，确保文件保存时写入BOM, 解决乱码问题
        file := FileOpen(WordFile, "w", "UTF-8")
        file.Write(Trim(newContent, "`n"))
        file.Close()
    }
    catch {
        ToolTip("错误：无法写入文件！")
        SetTimer(() => ToolTip(), -2000)
        return
    }

    HideAndReset()
    LoadWords()
    DisplayRandomWord()
}

; --- 加载单词文件的函数 (保持UTF-8读取) ---
LoadWords() {
    global Words, WordFile
    Words := []
    if not FileExist(WordFile) {
        MsgBox("错误: 单词文件 '" . WordFile . "' 未找到！", "错误", 48)
        ExitApp()
    }
    loop read, WordFile, "UTF-8" {
        if (A_LoopReadLine != "")
            Words.Push(A_LoopReadLine)
    }
}

; --- 隐藏ToolTip并重置状态的函数 ---
HideAndReset(*) {
    global IsTooltipVisible, CurrentWordLine
    ToolTip()
    IsTooltipVisible := false
    CurrentWordLine := ""
}

; --- 当鼠标左键点击时, 也隐藏 ToolTip ---
~LButton::
{
    if (IsTooltipVisible)
        HideAndReset()
}
