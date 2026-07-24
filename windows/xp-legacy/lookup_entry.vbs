' lookup_entry.vbs — prints "name|homepage_url" for a catalog id, used by
' fix.bat to resolve a use-alternative suggestion's display info.
' Usage: cscript //nologo lookup_entry.vbs <id>

Dim fso, ts, line, targetId, currentId, currentName, currentHomepage, eqPos, k, v

If WScript.Arguments.Count <> 1 Then
    WScript.Echo "Usage: lookup_entry.vbs <id>"
    WScript.Quit 1
End If

targetId = WScript.Arguments(0)
Set fso = CreateObject("Scripting.FileSystemObject")
Set ts = fso.OpenTextFile(fso.GetParentFolderName(WScript.ScriptFullName) & "\catalog.dat", 1)

currentId = ""
currentName = ""
currentHomepage = ""

Do Until ts.AtEndOfStream
    line = ts.ReadLine()
    If line = "[ENTRY]" Then
        currentId = "" : currentName = "" : currentHomepage = ""
    ElseIf line = "[/ENTRY]" Then
        If currentId = targetId Then
            WScript.Echo currentName & "|" & currentHomepage
            WScript.Quit 0
        End If
    ElseIf line = "[ISSUE]" Then
        ' stop reading entry-level fields once we hit the first issue block
        Do Until ts.AtEndOfStream
            line = ts.ReadLine()
            If line = "[/ENTRY]" Then
                If currentId = targetId Then
                    WScript.Echo currentName & "|" & currentHomepage
                    WScript.Quit 0
                End If
                Exit Do
            End If
        Loop
    ElseIf Len(line) > 0 Then
        eqPos = InStr(line, "=")
        If eqPos > 0 Then
            k = Left(line, eqPos - 1)
            v = Mid(line, eqPos + 1)
            If k = "id" Then currentId = v
            If k = "name" Then currentName = v
            If k = "homepage_url" Then currentHomepage = v
        End If
    End If
Loop
ts.Close

WScript.Echo "NOT FOUND"
WScript.Quit 1
