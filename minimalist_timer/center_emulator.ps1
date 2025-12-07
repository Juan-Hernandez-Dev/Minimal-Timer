# PowerShell script to center the Android emulator window

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WindowHelper {
    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

    [DllImport("user32.dll")]
    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

    [DllImport("user32.dll")]
    public static extern int EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

    [DllImport("user32.dll")]
    public static extern int GetWindowText(IntPtr hWnd, System.Text.StringBuilder lpString, int nMaxCount);

    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hWnd);

    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
}

public struct RECT {
    public int Left;
    public int Top;
    public int Right;
    public int Bottom;
}
"@

# Get screen dimensions
Add-Type -AssemblyName System.Windows.Forms
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.WorkingArea
$screenWidth = $screen.Width
$screenHeight = $screen.Height

Write-Host "Screen dimensions: $screenWidth x $screenHeight"

# Find emulator window
$found = $false
$emulatorWindow = [IntPtr]::Zero

$callback = {
    param($hwnd, $lParam)

    if ([WindowHelper]::IsWindowVisible($hwnd)) {
        $title = New-Object System.Text.StringBuilder 256
        [WindowHelper]::GetWindowText($hwnd, $title, 256) | Out-Null
        $titleStr = $title.ToString()

        # Look for common emulator window titles
        if ($titleStr -match "API|emulator|Android|qemu") {
            Write-Host "Found window: $titleStr"
            $script:emulatorWindow = $hwnd
            $script:found = $true
            return $false  # Stop enumeration
        }
    }
    return $true  # Continue enumeration
}

$delegateType = [WindowHelper+EnumWindowsProc]
$callbackDelegate = [System.Delegate]::CreateDelegate($delegateType, $callback)
[WindowHelper]::EnumWindows($callbackDelegate, [IntPtr]::Zero) | Out-Null

if ($found -and $emulatorWindow -ne [IntPtr]::Zero) {
    # Get window dimensions
    $rect = New-Object RECT
    [WindowHelper]::GetWindowRect($emulatorWindow, [ref]$rect) | Out-Null

    $windowWidth = $rect.Right - $rect.Left
    $windowHeight = $rect.Bottom - $rect.Top

    Write-Host "Window size: $windowWidth x $windowHeight"

    # Calculate center position
    $centerX = [Math]::Max(0, ($screenWidth - $windowWidth) / 2)
    $centerY = [Math]::Max(0, ($screenHeight - $windowHeight) / 2)

    Write-Host "Moving window to center: ($centerX, $centerY)"

    # Move window (SWP_NOSIZE = 0x0001, SWP_NOZORDER = 0x0004)
    [WindowHelper]::SetWindowPos($emulatorWindow, [IntPtr]::Zero, [int]$centerX, [int]$centerY, 0, 0, 0x0005) | Out-Null

    Write-Host "Emulator window centered successfully!"
} else {
    Write-Host "Could not find emulator window."
    Write-Host "Please make sure the emulator is running."
}
