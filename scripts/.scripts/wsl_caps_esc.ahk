#Requires AutoHotkey v2.0
; Swap Caps Lock and Escape in one Windows Terminal window: the one in front
; when settings/wsl.zsh starts this, i.e. the tab that was just opened. Not
; matched by title, tmux and the prompt rewrite that. Runs off the Linux disk;
; nothing of it is installed on Windows.
#SingleInstance Off
#NoTrayIcon
DetectHiddenWindows true

win := WinActive("ahk_exe WindowsTerminal.exe")
mark := "caps_esc<" win ">"
; no terminal in front, or an earlier tab of this window already started one
if !win || WinExist(mark " ahk_class AutoHotkey")
    ExitApp
WinSetTitle(mark, A_ScriptHwnd)
; leave with the window, so nothing outlives the session
SetTimer(() => WinExist("ahk_id " win) || ExitApp(), 5000)

#HotIf WinActive("ahk_id " win)
CapsLock::Esc
Esc::CapsLock
#HotIf
