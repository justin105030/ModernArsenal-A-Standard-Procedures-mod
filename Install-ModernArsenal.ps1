# Windows PowerShell 5.1. No Steam credentials, network access or elevation needed.
[CmdletBinding()]
param([string]$GameDir, [switch]$Uninstall)

function Test-GameFolder([string]$Folder) {
    return ($Folder -and
        [IO.File]::Exists([IO.Path]::Combine($Folder, 'Standard_Procedures.exe')) -and
        [IO.File]::Exists([IO.Path]::Combine($Folder, 'Standard_Procedures.pck')))
}

function Get-SteamGames {
    $roots = @(
        (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamPath
        (Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam' -ErrorAction SilentlyContinue).InstallPath
        (Get-ItemProperty 'HKLM:\SOFTWARE\Valve\Steam' -ErrorAction SilentlyContinue).InstallPath
        [IO.Path]::Combine([Environment]::GetFolderPath('ProgramFilesX86'), 'Steam')
    )
    foreach ($root in ($roots | Where-Object { $_ } | Sort-Object -Unique)) {
        $libraries = @($root)
        $vdf = [IO.Path]::Combine($root, 'steamapps', 'libraryfolders.vdf')
        if ([IO.File]::Exists($vdf)) {
            foreach ($line in (Get-Content -LiteralPath $vdf -Encoding UTF8 -ErrorAction SilentlyContinue)) {
                if ($line -match '^\s*"path"\s+"([^"]+)"') {
                    $libraries += $Matches[1].Replace('\\','\')
                }
            }
        }
        foreach ($library in $libraries) {
            $folder = [IO.Path]::Combine($library, 'steamapps', 'common', 'Standard Procedures')
            if (Test-GameFolder $folder) { [IO.Path]::GetFullPath($folder) }
        }
    }
}

function Select-GameFolder([switch]$Remove) {
    $action = if ($Remove) { 'Uninstall' } else { 'Install' }
    Add-Type -AssemblyName System.Windows.Forms
    $games = @(Get-SteamGames | Sort-Object -Unique)
    if ($games.Count -eq 1) {
        $prompt = "$action only Modern Arsenal here?" + [Environment]::NewLine + $games[0] +
            [Environment]::NewLine + 'Choose No to browse for a different copy.'
        $answer = [Windows.Forms.MessageBox]::Show($prompt, 'Modern Arsenal', 'YesNoCancel', 'Question')
        if ($answer -eq 'Yes') { return $games[0] }
        if ($answer -eq 'Cancel') { return }
    }
    $dialog = New-Object System.Windows.Forms.OpenFileDialog
    try {
        $dialog.Title = "Select Standard_Procedures.exe to $action Modern Arsenal"
        $dialog.Filter = 'Standard Procedures|Standard_Procedures.exe'
        if ($dialog.ShowDialog() -eq 'OK') {
            $selected = [IO.Path]::GetDirectoryName($dialog.FileName)
            if ($Remove) {
                $prompt = "Uninstall only Modern Arsenal here?" + [Environment]::NewLine + $selected
                if ([Windows.Forms.MessageBox]::Show($prompt, 'Modern Arsenal', 'YesNo', 'Question') -ne 'Yes') { return }
            }
            return $selected
        }
    } finally { $dialog.Dispose() }
}

function Merge-Autoload([string]$Text) {
    $entry = 'ModernArsenal="*res://mods/modern_arsenal/attach.gd"'
    $nl = [Environment]::NewLine
    if ($Text -match '\r?\n') { $nl = $Matches[0] }
    $lines = [regex]::Split($Text, '(?<=\n)')
    $section = -1
    $end = $lines.Count
    $current = -1
    $sp = -1
    $comment = ''
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i].Trim()
        if ($line.StartsWith('[')) {
            if ($line -cmatch '^\[\s*autoload\s*\]\s*([;#].*)?$') {
                if ($section -ge 0) { throw 'Multiple [autoload] sections. Check override.cfg first.' }
                $section = $i
            } elseif ($section -ge 0 -and $end -eq $lines.Count) { $end = $i }
        } elseif ($section -ge 0 -and $i -lt $end) {
            if ($line -cmatch '^SPMod\s*=') { $sp = $i }
            if ($line -cmatch '^ModernArsenal\s*=') {
                if ($current -ge 0) { throw 'Multiple ModernArsenal entries. Check override.cfg first.' }
                $current = $i
                if ($line -match '(\s*[;#].*)$') { $comment = $Matches[1] }
            }
        }
    }
    if ($section -lt 0) {
        if ($Text.Length -and !$Text.EndsWith([char]10)) { $Text += $nl }
        return $Text + '[autoload]' + $nl + $entry + $nl
    }
    if ($current -ge 0) {
        if ($current -gt $sp) {
            if ($lines[$current].Trim() -cmatch '^ModernArsenal\s*=\s*"\*res://mods/modern_arsenal/attach\.gd"\s*([;#].*)?$') {
                return $Text
            }
            $eol = [regex]::Match($lines[$current], '\r?\n$').Value
            $lines[$current] = $entry + $comment + $eol
            return $lines -join ''
        }
        $lines[$current] = ''
    }
    $prefix = $lines[0..($end - 1)] -join ''
    if (!$prefix.EndsWith([char]10)) { $prefix += $nl }
    return $prefix + $entry + $comment + $nl + (($lines | Select-Object -Skip $end) -join '')
}

function Remove-Autoload([string]$Text) {
    # Keep every other section, key, comment and line ending intact.
    $lines = [regex]::Split($Text, '(?<=\n)')
    $autoload = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line.TrimStart().StartsWith('[')) {
            $autoload = $line.Trim() -cmatch '^\[\s*autoload\s*\]\s*([;#].*)?$'
        } elseif ($autoload -and $line -cmatch '^\s*ModernArsenal\s*=') {
            if ($line -cnotmatch '^[ \t]*ModernArsenal\s*=\s*"\*?res://mods/modern_arsenal/attach\.gd"[ \t]*([;#][^\r\n]*)?(\r?\n)?\z') {
                throw 'Unexpected ModernArsenal entry in override.cfg. Check its path before uninstalling.'
            }
            if ($Matches[1]) { $lines[$i] = $Matches[1] + $Matches[2] }
            else { $lines[$i] = '' }
        }
    }
    return $lines -join ''
}

function Get-Payload {
    'mods/modern_arsenal/attach.gd'
    'mods/modern_arsenal/qbz191.glb'
    'mods/modern_arsenal/ak12.glb'
    'mods/modern_arsenal/m7.glb'
    'mods/modern_arsenal/ak308.glb'
    'mods/modern_arsenal/mp7.glb'
    'mods/modern_arsenal/ump45.glb'
    'mods/modern_arsenal/vityaz.glb'
    'mods/modern_arsenal/qcw05.glb'
    foreach ($id in 'ma_qbz191','magazine_ma_qbz191','ma_ak12','magazine_ma_ak12','ma_m7','magazine_ma_m7','ma_ak308','magazine_ma_ak308','ma_mp7','magazine_ma_mp7','ma_ump45','magazine_ma_ump45','ma_vityaz','magazine_ma_vityaz','ma_qcw05','magazine_ma_qcw05') {
        foreach ($index in 0..2) {
            $icon = "icon_$($id)_$index"
            "modern_arsenal_icons/$icon.ctex"
            "assets/textures/item/inventory_icons/$icon.png.import"
        }
    }
}

function Get-SafeTarget($Folder, $Relative) {
    $path = $Folder
    foreach ($part in $Relative.Split('/')) {
        $path = Join-Path $path $part
        if (Test-Path -LiteralPath $path) {
            if ([IO.File]::GetAttributes($path) -band [IO.FileAttributes]::ReparsePoint) {
                throw "Cannot modify files through a link at $path"
            }
        }
    }
    if ([IO.Directory]::Exists($path)) { throw "Expected a file at $path" }
    return $path
}

function Write-InstallFile($Path, [byte[]]$Bytes, $Replace) {
    $parent = [IO.Path]::GetDirectoryName($Path)
    [void][IO.Directory]::CreateDirectory($parent)
    $temp = Join-Path $parent ([IO.Path]::GetRandomFileName())
    try {
        [IO.File]::WriteAllBytes($temp, $Bytes)
        if ($Replace) { [IO.File]::Replace($temp, $Path, [NullString]::Value) }
        else { [IO.File]::Move($temp, $Path) }
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}

function Remove-PayloadFile([string]$Path) {
    [IO.File]::Delete($Path)
}

function Install-ModernArsenal([string]$Folder, [string]$BackupRoot, [switch]$Remove) {
    $ErrorActionPreference = 'Stop'
    if (!(Test-GameFolder $Folder)) { throw 'Select a game folder containing Standard_Procedures.exe and Standard_Procedures.pck.' }
    $Folder = (Get-Item -LiteralPath $Folder).FullName
    if ($Folder -eq $PSScriptRoot) { throw 'Extract this ZIP outside the game folder and run the installer there.' }
    if (Get-Process -Name Standard_Procedures -ErrorAction SilentlyContinue) { throw 'Close Standard Procedures and try again.' }

    # Disable the loader first on removal. Enable it last on installation.
    $names = @(Get-Payload) + 'override.cfg'
    if ($Remove) { [array]::Reverse($names) }
    $plan = @()
    foreach ($name in $names) {
        $target = Get-SafeTarget $Folder $name
        $exists = [IO.File]::Exists($target)
        if ($Remove -and !$exists) { continue }
        $delete = $Remove -and $name -ne 'override.cfg'
        [byte[]]$before = @()
        if ($exists) { $before = [IO.File]::ReadAllBytes($target) }
        if ($name -eq 'override.cfg') {
            $utf8 = [Text.UTF8Encoding]::new($false, $true)
            $text = $utf8.GetString($before)
            if ($text.Contains([char]0)) { throw 'Expected a UTF-8 override.cfg. No files changed.' }
            $bom = ''
            if ($text.StartsWith([string][char]0xFEFF, [StringComparison]::Ordinal)) {
                $bom = [string][char]0xFEFF
                $text = $text.Substring(1)
            }
            $updated = if ($Remove) { Remove-Autoload $text } else { Merge-Autoload $text }
            $bytes = $utf8.GetBytes($bom + $updated)
        } elseif ($delete) {
            $bytes = $null
        } else {
            $source = Join-Path $PSScriptRoot $name
            if (![IO.File]::Exists($source)) { throw "Missing $name. Extract the entire release ZIP first." }
            $bytes = [IO.File]::ReadAllBytes($source)
            if (!$bytes.Length) { throw "Empty file $name. Extract a fresh release." }
        }
        if (!$delete -and $exists -and [Linq.Enumerable]::SequenceEqual($before, $bytes)) { continue }
        $plan += [pscustomobject]@{ Name=$name; Path=$target; Exists=$exists; Before=$before; Bytes=$bytes; Delete=$delete }
    }
    if (!$plan.Count) {
        if ($Remove) { Write-Host 'Modern Arsenal is already uninstalled.' }
        else { Write-Host 'Modern Arsenal is already up to date.' }
        return
    }

    $backup = Join-Path $BackupRoot (Get-Date -Format 'yyyyMMdd-HHmmss-fffffff')
    foreach ($item in $plan) {
        if (!$item.Exists) { continue }
        $save = Join-Path $backup $item.Name
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($save))
        [IO.File]::Copy($item.Path, $save, $false)
    }
    if ([IO.Directory]::Exists($backup)) { Write-Host "Previous files saved in $backup" }

    $done = [Collections.Stack]::new()
    try {
        foreach ($item in $plan) {
            if ($item.Exists -and ![Linq.Enumerable]::SequenceEqual($item.Before, [IO.File]::ReadAllBytes($item.Path))) {
                throw "File changed during update: $($item.Name)"
            }
            if ($item.Delete) {
                Remove-PayloadFile $item.Path
                $done.Push($item)
                if (Test-Path -LiteralPath $item.Path) { throw "Could not remove $($item.Name)" }
                continue
            }
            Write-InstallFile $item.Path $item.Bytes $item.Exists
            $done.Push($item)
            if (![Linq.Enumerable]::SequenceEqual($item.Bytes, [IO.File]::ReadAllBytes($item.Path))) {
                throw "Could not verify $($item.Name)"
            }
        }
    } catch {
        $reason = $_.Exception.Message
        while ($done.Count) {
            $item = $done.Pop()
            try {
                if ($item.Delete) { Write-InstallFile $item.Path $item.Before $false }
                elseif ($item.Exists) { Write-InstallFile $item.Path $item.Before $true }
                else { [IO.File]::Delete($item.Path) }
            } catch { Write-Warning "Could not restore $($item.Path). Check the backup and game folder." }
        }
        if ($Remove) { throw "Uninstallation failed. $reason" }
        throw "Installation failed. $reason"
    }
    if ($Remove) {
        # Never recursively delete a directory or remove a shared parent.
        foreach ($dir in 'mods/modern_arsenal','modern_arsenal_icons') {
            $path = Join-Path $Folder $dir
            try {
                if ([IO.Directory]::Exists($path) -and ![IO.Directory]::GetFileSystemEntries($path).Length) {
                    [IO.Directory]::Delete($path, $false)
                }
            } catch { Write-Warning "Left directory in place: $path" }
        }
        Write-Host "Uninstalled Modern Arsenal from $Folder"
    } else { Write-Host "Installed Modern Arsenal in $Folder" }
}

# Dot-sourcing loads functions for isolated tests without starting the installer.
if ($MyInvocation.InvocationName -eq '.') { return }
$ErrorActionPreference = 'Stop'
try {
    if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) { throw 'This installer requires Windows.' }
    Write-Host 'Modern Arsenal 0.6.2 - Standard Procedures'
    if (!$GameDir) { $GameDir = Select-GameFolder -Remove:$Uninstall }
    if (!$GameDir) { Write-Host 'Cancelled. No files changed.'; exit 0 }
    Install-ModernArsenal $GameDir (Join-Path $env:LOCALAPPDATA 'ModernArsenal/Backups') -Remove:$Uninstall
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
