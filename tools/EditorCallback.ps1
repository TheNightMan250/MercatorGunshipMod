# Only adjust the unsigned Editor copy. Unity 6 ignores this invalid one-argument message.
$ErrorActionPreference='Stop'
$project='D:\NukOpModding\Blueprinter'
$copy="$project\Packages\nuclearoption\UniTask.dll"
if (Test-Path "$project\Temp\UnityLockfile") { throw 'Close Unity first' }
$original='EE3D3E4317ACAA430C7DA193B6B53DDA457193A9BD81B55D0148A5472ABD1022'
$cecil=Get-ChildItem "$project\Library\PackageCache\com.unity.nuget.mono-cecil*\Mono.Cecil.dll" | Select-Object -First 1
Add-Type -Path $cecil.FullName
$asm=[Mono.Cecil.AssemblyDefinition]::ReadAssembly($copy)
try {
    $type=$asm.MainModule.GetType('Cysharp.Threading.Tasks.Triggers.AsyncParticleUpdateJobScheduledTrigger')
    if ($type.Methods.Name -contains 'EditorUnusedParticleJobCallback') {return}
    if ((Get-FileHash $copy).Hash -ne $original -or $asm.Name.HasPublicKey) { throw 'Unexpected UniTask build' }
    $method=@($type.Methods | Where-Object { $_.Name -eq 'OnParticleUpdateJobScheduled' -and $_.Parameters.Count -eq 1 })
    if ($method.Count -ne 1) {throw 'Unexpected callback signature'}
    $method[0].Name='EditorUnusedParticleJobCallback'
    $temp='D:\NukOpModding\Downloads\UniTask.editor.dll'
    $asm.Write($temp)
} finally { $asm.Dispose() }
Copy-Item -LiteralPath $temp -Destination $copy -Force
