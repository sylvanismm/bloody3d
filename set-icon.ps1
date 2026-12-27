# Adds icon.png (256 x 256) to a built program, for Explorer and the taskbar. Blood's linker cannot.
# Usage: powershell -ExecutionPolicy Bypass -File set-icon.ps1 [bloody3d.exe]
param([string]$Program = "$PSScriptRoot\bloody3d.exe")
$ErrorActionPreference = 'Stop'
Add-Type -Namespace B3D -Name Res -MemberDefinition @'
[DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] public static extern IntPtr BeginUpdateResourceW(string file, bool deleteOld);
[DllImport("kernel32.dll", SetLastError = true)] public static extern bool UpdateResourceW(IntPtr h, IntPtr type, IntPtr name, ushort lang, byte[] data, uint size);
[DllImport("kernel32.dll", SetLastError = true)] public static extern bool EndUpdateResourceW(IntPtr h, bool discard);
'@
$png = [IO.File]::ReadAllBytes("$PSScriptRoot\icon.png")
# One entry: 256 x 256 (written as 0), 32 bits a pixel, stored as icon 1.
$group = [byte[]](0,0, 1,0, 1,0, 0,0,0,0, 1,0, 32,0) + [BitConverter]::GetBytes([uint32]$png.Length) + [byte[]](1,0)
$h = [B3D.Res]::BeginUpdateResourceW((Resolve-Path $Program).Path, $false)
if ($h -eq [IntPtr]::Zero) { throw "could not open $Program; close it first if it is running" }
$ok = [B3D.Res]::UpdateResourceW($h, [IntPtr]3, [IntPtr]1, 1033, $png, $png.Length) -and [B3D.Res]::UpdateResourceW($h, [IntPtr]14, [IntPtr]1, 1033, $group, $group.Length)
if (-not ([B3D.Res]::EndUpdateResourceW($h, -not $ok) -and $ok)) { throw "could not add the icon to $Program" }
"added the icon to $Program"
