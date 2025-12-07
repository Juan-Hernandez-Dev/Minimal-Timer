# Force center ANY visible window - useful for stuck emulator

Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;

public class Win32 {
    [DllImport("user32.dll")]
    public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Auto)]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);

    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

    [DllImport("user32.dll")]
    [return: MarshalAs(UnmanagedType.Bool)]
    public static extern bool IsWindowVisible(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();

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
Write-Host "`nSearching for ALL visible windows..."
Write-Host "=" * 60

# List to store ALL windows
$allWindows = @()

# Enumerate all windows
$enumProc = {
    param($hwnd, $lParam)

    if ([Win32]::IsWindowVisible($hwnd)) {
        $title = New-Object System.Text.StringBuilder 256
        [Win32]::GetWindowText($hwnd, $title, 256) | Out-Null
        $titleStr = $title.ToString()

        if ($titleStr -ne "" -and $titleStr.Length -gt 2) {
            $rect = New-Object RECT
            [Win32]::GetWindowRect($hwnd, [ref]$rect) | Out-Null
            $width = $rect.Right - $rect.Left
            $height = $rect.Bottom - $rect.Top

            # Only include windows with reasonable size
            if ($width -gt 100 -and $height -gt 100) {
                $script:allWindows += @{
                    Handle = $hwnd
                    Title = $titleStr
                    Width = $width
                    Height = $height
                    Top = $rect.Top
                }
            }
        }
    }
    return $true
}

# Create delegate and enumerate
$delegate = [Win32+EnumWindowsProc]$enumProc
[Win32]::EnumWindows($delegate, [IntPtr]::Zero) | Out-Null

# Display all windows
$index = 1
foreach ($win in $allWindows) {
    $stuck = if ($win.Top -lt 0) { " [STUCK AT TOP!]" } else { "" }
    Write-Host "$index. $($win.Title) - Size: $($win.Width)x$($win.Height), Top: $($win.Top)$stuck"
    $index++
}

Write-Host "`n" + ("=" * 60)

# Find stuck windows (top < 0)
$stuckWindows = $allWindows | Where-Object { $_.Top -lt 0 }

if ($stuckWindows.Count -gt 0) {
    Write-Host "`nFound $($stuckWindows.Count) window(s) stuck at top of screen!"
    Write-Host "Centering all stuck windows..."

    foreach ($win in $stuckWindows) {
        $hwnd = $win.Handle
        $windowWidth = $win.Width
        $windowHeight = $win.Height

        # Calculate center position
        $centerX = [Math]::Max(0, [int](($screenWidth - $windowWidth) / 2))
        $centerY = [Math]::Max(0, [int](($screenHeight - $windowHeight) / 2))

        Write-Host "`nCentering: $($win.Title)"
        Write-Host "  Moving to: X=$centerX, Y=$centerY"

        # Move window
        $result = [Win32]::SetWindowPos($hwnd, [IntPtr]::Zero, $centerX, $centerY, 0, 0, 0x0045)

        if ($result) {
            Write-Host "  SUCCESS!"
        } else {
            Write-Host "  Failed - try running as administrator"
        }
    }
} else {
    Write-Host "`nNo stuck windows found."
    Write-Host "If you see your emulator in the list above, enter its number to center it:"
    $choice = Read-Host "Enter number (or press Enter to skip)"

    if ($choice -match '^\d+$') {
        $choiceNum = [int]$choice
        if ($choiceNum -gt 0 -and $choiceNum -le $allWindows.Count) {
            $win = $allWindows[$choiceNum - 1]
            $hwnd = $win.Handle

            $centerX = [Math]::Max(0, [int](($screenWidth - $win.Width) / 2))
            $centerY = [Math]::Max(0, [int](($screenHeight - $win.Height) / 2))

            Write-Host "`nCentering: $($win.Title)"
            $result = [Win32]::SetWindowPos($hwnd, [IntPtr]::Zero, $centerX, $centerY, 0, 0, 0x0045)

            if ($result) {
                Write-Host "SUCCESS!"
            } else {
                Write-Host "Failed - try running as administrator"
            }
        }
    }
}

Write-Host "`nDone!"
