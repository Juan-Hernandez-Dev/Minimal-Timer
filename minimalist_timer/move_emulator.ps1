# PowerShell script to move the Android emulator window to a visible position

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WindowHelper {
    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

    [DllImport("user32.dll")]
    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

    [DllImport("user32.dll")]
    public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
}
"@

# Try to find the emulator window
$windowTitle = "Medium Phone API 36.1"
$hwnd = [WindowHelper]::FindWindow($null, $windowTitle)

if ($hwnd -ne [IntPtr]::Zero) {
    Write-Host "Found emulator window, moving to position (100, 100)..."
    # SWP_NOSIZE = 0x0001, SWP_NOZORDER = 0x0004
    [WindowHelper]::SetWindowPos($hwnd, [IntPtr]::Zero, 100, 100, 0, 0, 0x0005)
    Write-Host "Window moved successfully!"
} else {
    Write-Host "Emulator window not found. Make sure it's running."
    Write-Host "Window title should be: $windowTitle"
}
