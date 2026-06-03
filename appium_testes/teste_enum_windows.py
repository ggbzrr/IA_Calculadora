"""Encontra a janela do Flutter app via PowerShell."""
import subprocess, sys, time, re

sys.stdout.reconfigure(encoding='utf-8')
EXE_PATH = r"C:\Users\ggbzr\Documents\Projetos\IA_Calculadora\calculadora\build\windows\x64\runner\Release\calculadora.exe"

# Inicia o app
proc = subprocess.Popen([EXE_PATH])
pid = proc.pid
print(f"App PID: {pid}")
time.sleep(4)

# Usa PowerShell para listar todas as janelas do processo
ps_script = f"""
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32 {{
    [DllImport("user32.dll")]
    public static extern bool EnumWindows(EnumWindowsProc enumProc, IntPtr lParam);
    [DllImport("user32.dll")]
    public static extern uint GetWindowThreadProcessId(IntPtr hWnd, out uint lpdwProcessId);
    [DllImport("user32.dll")]
    public static extern bool IsWindowVisible(IntPtr hWnd);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetWindowText(IntPtr hWnd, System.Text.StringBuilder lpString, int nMaxCount);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern int GetClassName(IntPtr hWnd, System.Text.StringBuilder lpClassName, int nMaxCount);
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
}}
"@
$pid = {pid}
$results = @()
$callback = [Win32+EnumWindowsProc]{{
    param($hWnd, $lParam)
    $procId = [uint32]0
    [Win32]::GetWindowThreadProcessId($hWnd, [ref]$procId) | Out-Null
    if ($procId -eq $pid) {{
        $title = New-Object System.Text.StringBuilder 256
        $class = New-Object System.Text.StringBuilder 256
        [Win32]::GetWindowText($hWnd, $title, 256) | Out-Null
        [Win32]::GetClassName($hWnd, $class, 256) | Out-Null
        $visible = [Win32]::IsWindowVisible($hWnd)
        Write-Host "HWND:0x$($hWnd.ToInt64().ToString('X')) Title:'$($title.ToString())' Class:'$($class.ToString())' Visible:$visible"
    }}
    return $true
}}
[Win32]::EnumWindows($callback, [IntPtr]::Zero)
"""

result = subprocess.run(
    ['powershell', '-Command', ps_script],
    capture_output=True, text=True, timeout=15
)
print(result.stdout)
if result.stderr:
    print("STDERR:", result.stderr[:500])

proc.terminate()
