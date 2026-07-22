$ErrorActionPreference = "Stop"

$adb = "C:\DevTools\AndroidSDK\platform-tools\adb.exe"
$device = "127.0.0.1:5555"

# --- connect ---
& $adb connect $device

# --- capture screen straight into a RAM buffer (no adb pull, no file) ---
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName = $adb
$psi.Arguments = "-s $device exec-out screencap -p"
$psi.RedirectStandardOutput = $true
$psi.UseShellExecute = $false
$psi.CreateNoWindow = $true

$proc = [System.Diagnostics.Process]::Start($psi)
$ms = New-Object System.IO.MemoryStream
$proc.StandardOutput.BaseStream.CopyTo($ms)
$proc.WaitForExit()
$pngBytes = $ms.ToArray()
$ms.Dispose()
$proc.Dispose()

Write-Host "Captured $($pngBytes.Length) bytes into RAM (no disk write)"

if ($pngBytes.Length -eq 0) {
    Write-Host "ERROR: empty capture"
    exit 1
}

# --- OCR entirely in memory using Windows' built-in OCR engine ---
Add-Type -AssemblyName System.Runtime.WindowsRuntime
[Windows.Media.Ocr.OcrEngine, Windows.Media.Ocr, ContentType = WindowsRuntime] | Out-Null
[Windows.Graphics.Imaging.BitmapDecoder, Windows.Graphics.Imaging, ContentType = WindowsRuntime] | Out-Null
[Windows.Storage.Streams.InMemoryRandomAccessStream, Windows.Storage.Streams, ContentType = WindowsRuntime] | Out-Null
[Windows.Storage.Streams.DataWriter, Windows.Storage.Streams, ContentType = WindowsRuntime] | Out-Null

Function Await($WinRtTask, $ResultType) {
    $asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
    })[0]
    $netTask = $asTaskGeneric.MakeGenericMethod($ResultType).Invoke($null, @($WinRtTask))
    $netTask.Wait(-1) | Out-Null
    $netTask.Result
}

$stream = New-Object Windows.Storage.Streams.InMemoryRandomAccessStream
$writer = New-Object Windows.Storage.Streams.DataWriter($stream)
$writer.WriteBytes($pngBytes)
Await ($writer.StoreAsync()) ([uint32]) | Out-Null
$writer.DetachStream() | Out-Null
$stream.Seek(0)

$decoder = Await ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
$softwareBitmap = Await ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])

$ocrEngine = [Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
if ($null -eq $ocrEngine) {
    Write-Host "ERROR: no OCR engine available for the installed language pack"
    exit 1
}
$ocrResult = Await ($ocrEngine.RecognizeAsync($softwareBitmap)) ([Windows.Media.Ocr.OcrResult])

$recognizedText = $ocrResult.Text
Write-Host "----- OCR TEXT -----"
Write-Host $recognizedText
Write-Host "--------------------"

$found = $recognizedText -imatch "tuca"
Write-Host "CONTAINS_TUCA=$found"

# --- clear the capture from RAM ---
$pngBytes = $null
$softwareBitmap.Dispose()
$stream.Dispose()
$writer.Dispose()
[System.GC]::Collect()
Write-Host "RAM buffer cleared"
