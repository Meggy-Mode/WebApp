Write-Host 'Enabled System'
Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text; // Ensure StringBuilder is available

public class User32 {
    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();

    [DllImport("user32.dll")]
    public static extern int GetWindowText(IntPtr hWnd, StringBuilder text, int count);

    [DllImport("user32.dll")]
    public static extern bool PostMessage(IntPtr hWnd, uint Msg, IntPtr wParam, IntPtr lParam);
}
"@


function Get-ActiveWindowTitle {
    $buffer = New-Object System.Text.StringBuilder 1024
    $handle = [User32]::GetForegroundWindow()
    [User32]::GetWindowText($handle, $buffer, $buffer.Capacity) | Out-Null
    return @{ Title = $buffer.ToString(); Handle = $handle }
}

$closeMessage = 0x0010  # WM_CLOSE

while ($true) {
    $active = Get-ActiveWindowTitle
    $title = $active.Title
    $handle = $active.Handle

    if ($title -match "gmail|mail|google|youtube|geforce|nvidia") {
      Write-Host "Blocked term found in: $title"

      #Send-AlertEmail -subject "Flagged Window Detected" -body "Title: $title on $(Get-Date)"

      [User32]::PostMessage($handle, $closeMessage, [IntPtr]::Zero, [IntPtr]::Zero)
      shutdown.exe /s /t 5
      break
    }

    Start-Sleep -Seconds 2
}

