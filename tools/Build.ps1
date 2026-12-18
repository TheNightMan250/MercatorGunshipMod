[CmdletBinding()]
param([Parameter(Mandatory)][ValidateSet('Compile','Assemblies','Assets','References','Bundle','Test')][string]$Stage)
$ErrorActionPreference='Stop'
$root='D:\NukOpModding'
$project="$root\Blueprinter"
$editor='D:\Unity\Editors\6000.3.28f1\Editor\Unity.exe'
$log="$root\Logs\$Stage.log"
$target="$project\Packages\com.nikkorap.blueprinter\Editor\LocalPipeline.cs"
if (Test-Path "$project\Temp\UnityLockfile") { throw 'Close this Unity project before running a batch stage.' }
if ($Stage -eq 'Assets' -and !(Select-String -Path "$root\Logs\rip.log" -SimpleMatch 'Finished post-export' -Quiet)) { throw 'Export incomplete' }
if ($Stage -eq 'Assemblies' -and (Test-Path "$project\Packages\nuclearoption")) { throw 'Existing game package. Use Project Setup to deliberately reimport.' }
if (!(Test-Path $target) -or (Get-FileHash $target).Hash -ne (Get-FileHash "$PSScriptRoot\LocalPipeline.cs").Hash) {
    Copy-Item "$PSScriptRoot\LocalPipeline.cs" $target
}
$arguments="-batchmode -job-worker-count 3 -accept-apiupdate -projectPath $project -quit -logFile $log"
if ($Stage -ne 'Compile') { $arguments += " -executeMethod Blueprinter.LocalPipeline.$Stage" }
$process=Start-Process $editor -ArgumentList $arguments -WindowStyle Hidden -PassThru
$process.WaitForExit()
$markers=@{Assemblies='Imported game assemblies'; Assets='Imported game assets'; References='unreadable=0 missingScripts=0 missingRefs=0 skippedValidation=0'; Bundle="Built bundle '_donotship'"; Test="Local035Probe_1.0.0.nobp"}
if ($process.ExitCode -ne 0 -or (Select-String -Path $log -Pattern 'error CS\d+|\[Blueprinter\].*([Ee]rror|[Ff]ailed to build)' -Quiet)) { throw "Check $log (exit $($process.ExitCode))" }
if ($markers[$Stage] -and !(Select-String -Path $log -SimpleMatch $markers[$Stage] -Quiet)) { throw "Expected output missing. Check $log" }
if ($Stage -eq 'Bundle' -and !(Test-Path "$project\BlueprinterCache\Assetbundles\_donotship" -PathType Leaf)) { throw 'Bundle missing' }
if ($Stage -eq 'Test' -and !(Test-Path "$root\Builds\Local035Probe_1.0.0.nobp" -PathType Leaf)) { throw 'Test package missing' }
Write-Output "Finished $Stage. Review $log."
