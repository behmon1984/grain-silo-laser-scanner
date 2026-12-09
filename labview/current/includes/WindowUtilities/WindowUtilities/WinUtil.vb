Imports System.Runtime.InteropServices

Public Class WinUTIL
    ' flags for ShowWindow, for more see, http://msdn.microsoft.com/en-us/library/windows/desktop/ms633548%28v=vs.85%29.aspx
    Private Enum ShowWindowCommand As Integer
        Hide = 0
        Show = 5
        Minimize = 6
        Restore = 9
    End Enum

    ' Set a specified window's show state 
    <DllImport("user32.dll", SetLastError:=True, CharSet:=CharSet.Auto)>
    Private Shared Function ShowWindow(ByVal hwnd As IntPtr, ByVal nCmdShow As ShowWindowCommand) As Boolean
    End Function

    ' Determine whether the specified window handle identifies an existing window
    <DllImport("user32.dll", CharSet:=CharSet.Auto, SetLastError:=True)>
    Private Shared Function IsWindow(ByVal hWnd As IntPtr) As Boolean
    End Function

    ' Determines whether a specified window is minimized.
    Private Declare Auto Function IsIconic Lib "user32.dll" (ByVal hwnd As IntPtr) As Boolean

    ' variable to save window handle
    Private calc_hWnd As IntPtr

    ' launch windows calculator minimized and hidden
    Public Sub HideWindow(WindowName As String)
        Dim mywindow As Integer
        Dim processRunning As Process() = Process.GetProcesses()
        For Each pr As Process In processRunning
            If pr.MainWindowTitle = WindowName Then
                mywindow = pr.MainWindowHandle.ToInt32()
                ShowWindow(mywindow, ShowWindowCommand.Hide)
            End If
        Next
    End Sub

End Class