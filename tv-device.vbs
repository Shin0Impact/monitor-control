' Runs tv-device.ps1 with no window. Usage: wscript tv-device.vbs Enable|Disable
Set sh = CreateObject("WScript.Shell")
dir = Left(WScript.ScriptFullName, InStrRev(WScript.ScriptFullName, "\"))
sh.Run "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & dir & "tv-device.ps1"" -Action " & WScript.Arguments(0), 0, True
