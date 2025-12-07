# Simple PowerShell script to center the Android emulator window

Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;

public class Win32 {
    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Auto)]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);

    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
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
Write-Host "Searching for emulator window..."

# List to store found windows
$windows = @()

# Enumerate all windows
$enumProc = {
    param($hwnd, $lParam)

    if ([Win32]::IsWindowVisible($hwnd)) {
        $title = New-Object System.Text.StringBuilder 256
        [Win32]::GetWindowText($hwnd, $title, 256) | Out-Null
        $titleStr = $title.ToString()

        if ($titleStr -ne "") {
            # Look for emulator-related windows
            if ($titleStr -match "emulator|Android|API|qemu") {
                $script:windows += @{Handle = $hwnd; Title = $titleStr}
                Write-Host "Found: $titleStr"
            }
        }
    }
    return $true
}

# Create delegate and enumerate
$delegate = [Win32+EnumWindowsProc]$enumProc
[Win32]::EnumWindows($delegate, [IntPtr]::Zero) | Out-Null

if ($windows.Count -gt 0) {
    # Use the first matching window
    $targetWindow = $windows[0]
    $hwnd = $targetWindow.Handle

    Write-Host "`nCentering window: $($targetWindow.Title)"

    # Get current window size
    $rect = New-Object RECT
    [Win32]::GetWindowRect($hwnd, [ref]$rect) | Out-Null

    $windowWidth = $rect.Right - $rect.Left
    $windowHeight = $rect.Bottom - $rect.Top

    Write-Host "Window size: $windowWidth x $windowHeight"

    # Calculate center position
    $centerX = [Math]::Max(0, [int](($screenWidth - $windowWidth) / 2))
    $centerY = [Math]::Max(0, [int](($screenHeight - $windowHeight) / 2))

    Write-Host "Moving to: X=$centerX, Y=$centerY"

    # Move window (SWP_NOSIZE = 0x0001, SWP_NOZORDER = 0x0004, SWP_SHOWWINDOW = 0x0040)
    $result = [Win32]::SetWindowPos($hwnd, [IntPtr]::Zero, $centerX, $centerY, 0, 0, 0x0045)

    if ($result) {
        Write-Host "SUCCESS! Emulator window centered."
    } else {
        Write-Host "Failed to move window. Try running as administrator."
    }
} else {
    Write-Host "`nNo emulator window found."
    Write-Host "Make sure the Android emulator is running."
}
