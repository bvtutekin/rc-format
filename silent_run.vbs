' RC-Format Silent Launcher
' Runs rc-format-engine.bat completely hidden (no flashing CMD window)
Option Explicit

Dim shell, args, cmd, i
Set shell = CreateObject("WScript.Shell")
Set args = WScript.Arguments

If args.Count = 0 Then WScript.Quit 1

cmd = "cmd.exe /c """
For i = 0 To args.Count - 1
    If i > 0 Then cmd = cmd & " "
    cmd = cmd & """" & args(i) & """"
Next
cmd = cmd & """"

shell.Run cmd, 0, False
