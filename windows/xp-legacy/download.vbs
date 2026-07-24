' download.vbs — fetches a URL to a local path using MSXML2.XMLHTTP + ADODB.Stream
' (both present on XP by default), since XP has no curl/PowerShell to rely on.
' Usage: cscript //nologo download.vbs <url> <destPath>

Dim url, destPath, http, stream

If WScript.Arguments.Count <> 2 Then
    WScript.Echo "Usage: download.vbs <url> <destPath>"
    WScript.Quit 1
End If

url = WScript.Arguments(0)
destPath = WScript.Arguments(1)

Set http = CreateObject("MSXML2.XMLHTTP")
http.Open "GET", url, False
http.Send

If http.Status <> 200 Then
    WScript.Echo "Download failed: HTTP " & http.Status
    WScript.Quit 1
End If

Set stream = CreateObject("ADODB.Stream")
stream.Type = 1 ' binary
stream.Open
stream.Write http.responseBody
stream.SaveToFile destPath, 2 ' overwrite
stream.Close

WScript.Echo "Saved to " & destPath
