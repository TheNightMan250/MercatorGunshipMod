# AssetRipper 2.0.0 writes zero lengths in otherwise valid 44-byte PCM headers.
$ErrorActionPreference='Stop'
$folder='D:\NukOpModding\Blueprinter\Assets\Blueprinter\_donotship\AudioClip'
$count=0
foreach ($file in Get-ChildItem -LiteralPath $folder -Filter '*_PLACEHOLDER.wav' -File) {
    $b=[IO.File]::ReadAllBytes($file.FullName)
    if ($b.Length -le 44 -or [Text.Encoding]::ASCII.GetString($b,0,4) -ne 'RIFF' -or
        [Text.Encoding]::ASCII.GetString($b,8,8) -ne 'WAVEfmt ' -or
        [BitConverter]::ToUInt32($b,16) -ne 16 -or [BitConverter]::ToUInt16($b,20) -ne 1 -or
        [Text.Encoding]::ASCII.GetString($b,36,4) -ne 'data' -or
        [BitConverter]::ToUInt32($b,4) -ne 0 -or [BitConverter]::ToUInt32($b,40) -ne 0) { continue }
    $align=[BitConverter]::ToUInt16($b,32)
    if (!$align -or ($b.Length-44)%$align) { throw "Invalid frame count in $file" }
    $stream=[IO.File]::OpenWrite($file.FullName)
    try {
        $stream.Position=4
        $stream.Write([BitConverter]::GetBytes([uint32]($b.Length-8)),0,4)
        $stream.Position=40
        $stream.Write([BitConverter]::GetBytes([uint32]($b.Length-44)),0,4)
    } finally { $stream.Dispose() }
    $count++
}
Write-Output "Repaired $count placeholder WAV headers."
