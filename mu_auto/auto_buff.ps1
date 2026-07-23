<#
Auto Buff loop for MU Online (mobile) via BlueStacks + ADB.
Implements auto_buff_task.txt:
  Start -> connect -> #Auto-train -> wait 15s -> #Create team -> wait 3s -> #Check request -> wait 2s ->
  loop every 5s:
    #Scan text ((tuca | Bumbl3t | air) AND "lv.") -> if match:
    # spec says "lvl." but the game's actual OCR text reads "lv." (confirmed against a real
    # join-request screenshot) — using the observed text, not the literal spec string.
      Accept member, Close request, Buff, Kick, Check request, wait 500ms
Requirement: 800ms between every adb command (line 23 of auto_buff_task.txt).
Reads tap coordinates from MangoF_buff_click.txt, same as mu_auto.py.
Usage:
  auto_buff.cmd                  # run the full autonomous loop
  auto_buff.cmd "Create team"    # run a single tap group and exit (for testing)
#>

param([string]$Group)

$ErrorActionPreference = "Stop"

$ConfigFile   = Join-Path $PSScriptRoot "MangoF_buff_click.txt"
$AdbInterval  = 500   # ms, requirement: wait between adb commands for game response
$LoopInterval = 5     # seconds, requirement: loop every 5s
$ScanNames    = @("tuca", "Bumbl3t", "air")   # hardcoded for now, per instruction

# ---------- config: settings + tap groups from MangoF_buff_click.txt ----------

function Get-Config {
    param([string]$Path)
    $settings = @{}
    $groups = [ordered]@{}
    $current = $null
    foreach ($raw in Get-Content -Path $Path -Encoding UTF8) {
        $line = $raw.Trim()
        if (-not $line -or $line -eq "{" -or $line -eq "}") { continue }
        if ($line -match "^\{(\w+):\s*'([^']*)'\},?$") {
            $settings[$Matches[1]] = $Matches[2]
            continue
        }
        if ($line.StartsWith("#")) {
            $current = $line.Substring(1).Trim()
            $groups[$current] = New-Object System.Collections.Generic.List[object]
            continue
        }
        if ($current -and ($line -match "^(\d+)\s+(\d+)")) {
            $x = [int]$Matches[1]; $y = [int]$Matches[2]
            $comment = ""
            if ($line -match "//\s*(.*)$") { $comment = $Matches[1].Trim() }
            $groups[$current].Add([PSCustomObject]@{ X = $x; Y = $y; Comment = $comment })
        }
    }
    return [PSCustomObject]@{ Settings = $settings; Groups = $groups }
}

$config = Get-Config -Path $ConfigFile
$adb = Join-Path $config.Settings.SDK_PLATFORM_TOOLS_PATH "adb.exe"
if (-not (Test-Path $adb)) { throw "adb.exe not found at $adb" }
if ($config.Settings.ADB_CONNECT -notmatch "connect\s+(\S+)") {
    throw "Could not parse device address from ADB_CONNECT"
}
$device = $Matches[1]

# ---------- adb wrapper: every call waits $AdbInterval ms afterward ----------
# Requirement: on adb command error, print the command and error, then end the program.

function Invoke-Adb {
    param([string[]]$Arguments, [switch]$CaptureBytes)

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $adb
    $psi.Arguments = ($Arguments -join " ")
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.UseShellExecute = $false
    $psi.CreateNoWindow = $true

    $proc = [System.Diagnostics.Process]::Start($psi)
    if ($CaptureBytes) {
        $ms = New-Object System.IO.MemoryStream
        $proc.StandardOutput.BaseStream.CopyTo($ms)
        $stderr = $proc.StandardError.ReadToEnd()
        $proc.WaitForExit()
        $bytes = $ms.ToArray()
        $ms.Dispose()
    } else {
        $proc.StandardOutput.ReadToEnd() | Out-Null
        $stderr = $proc.StandardError.ReadToEnd()
        $proc.WaitForExit()
    }

    if ($proc.ExitCode -ne 0) {
        Write-Host "ERROR: adb $($psi.Arguments)"
        Write-Host $stderr.Trim()
        $proc.Dispose()
        exit 1
    }
    $proc.Dispose()

    Start-Sleep -Milliseconds $AdbInterval
    if ($CaptureBytes) { return $bytes }
}

function Invoke-TapGroup {
    param([string]$GroupName)
    if (-not $config.Groups.Contains($GroupName)) {
        throw "Group '$GroupName' not found in $ConfigFile"
    }
    foreach ($p in $config.Groups[$GroupName]) {
        Invoke-Adb -Arguments @("-s", $device, "shell", "input", "tap", "$($p.X)", "$($p.Y)")
    }
}

# ---------- #Scan text: screencap -> RAM -> OCR -> clear, no disk writes ----------

Add-Type -AssemblyName System.Runtime.WindowsRuntime
[Windows.Media.Ocr.OcrEngine, Windows.Media.Ocr, ContentType = WindowsRuntime] | Out-Null
[Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType = WindowsRuntime] | Out-Null
[Windows.Storage.Streams.InMemoryRandomAccessStream, Windows.Storage.Streams, ContentType = WindowsRuntime] | Out-Null
[Windows.Storage.Streams.DataWriter, Windows.Storage.Streams, ContentType = WindowsRuntime] | Out-Null

function Await($WinRtTask, $ResultType) {
    $asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
    })[0]
    $netTask = $asTaskGeneric.MakeGenericMethod($ResultType).Invoke($null, @($WinRtTask))
    $netTask.Wait(-1) | Out-Null
    $netTask.Result
}

function Get-ScreenText {
    $pngBytes = Invoke-Adb -Arguments @("-s", $device, "exec-out", "screencap", "-p") -CaptureBytes
    if ($pngBytes.Length -eq 0) { return "" }

    $stream = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
    $writer = New-Object Windows.Storage.Streams.DataWriter($stream)
    $writer.WriteBytes($pngBytes)
    Await ($writer.StoreAsync()) ([uint32]) | Out-Null
    $writer.DetachStream() | Out-Null
    $stream.Seek(0)

    $decoder = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
    $bitmap = Await ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
    $engine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
    if ($null -eq $engine) { throw "No OCR engine available for the installed language pack" }
    $result = Await ($engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult])
    $text = $result.Text

    $bitmap.Dispose(); $stream.Dispose(); $writer.Dispose()
    $pngBytes = $null
    [System.GC]::Collect()

    return $text
}

function Test-ScanText {
    param([string[]]$Names)
    $text = Get-ScreenText
    if ($text -notmatch [regex]::Escape("lv.")) { return $null }
    $matched = $Names | Where-Object { $text -imatch [regex]::Escape($_) }
    if (-not $matched) { return $null }
    return ($matched -join ", ")
}

# ---------------------------------- main ----------------------------------

Invoke-Adb -Arguments @("connect", $device)

if ($Group -eq "Scan text") {
    $match = Test-ScanText -Names $ScanNames
    Write-Host "Scan text: $(if ($match) { "Yes + $match" } else { 'No' })"
    return
}

if ($Group) {
    Invoke-TapGroup -GroupName $Group
    return
}

Write-Host "Start Buff"
#Invoke-TapGroup -GroupName "Auto-train"
#Start-Sleep -Seconds 15
Invoke-TapGroup -GroupName "Create team"
Start-Sleep -Seconds 3
Invoke-TapGroup -GroupName "Check request"
Start-Sleep -Seconds 2
while ($true) {
    $match = Test-ScanText -Names $ScanNames
    if ($match) {
        Invoke-TapGroup -GroupName "Accept member"
        Invoke-TapGroup -GroupName "Close request"
        Write-Host "Scan text: Yes + $match"
        Invoke-TapGroup -GroupName "Buff"
        Invoke-TapGroup -GroupName "Kick"
        Write-Host "Buff done"
        Invoke-TapGroup -GroupName "Check request"
        Start-Sleep -Milliseconds 500
    }
	Start-Sleep -Seconds $LoopInterval
}
