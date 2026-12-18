$ErrorActionPreference='Stop'
$editor='D:\NukOpModding\Blueprinter\Packages\com.nikkorap.blueprinter\Editor'
function Update-EditorSource($path,$before,$after) {
    $source=[IO.File]::ReadAllText($path)
    if ($source.Contains($after)) { return }
    if (!$source.Contains($before)) { throw "Unexpected Blueprinter version at $path" }
    [IO.File]::WriteAllText($path,$source.Replace($before,$after))
}
Update-EditorSource "$editor\BlueprinterAssets.cs" 'path => !IsStaleGameAssetPath(path)' 'path => !IsStaleGameAssetPath(path) && !path.EndsWith(".unity", System.StringComparison.OrdinalIgnoreCase)'
$importer="$editor\Setup\AssetRipperImporter.cs"
Update-EditorSource $importer 'return !IncludedResourceFolderNames.Contains(resourceFolder);' @'
if (resourcePath.StartsWith("tacscreen/boot/", StringComparison.OrdinalIgnoreCase) ||
                resourcePath.StartsWith("missionimages/DefaultMissionImage.", StringComparison.OrdinalIgnoreCase) ||
                resourcePath.StartsWith("missionimages/01. Convoy Attack.", StringComparison.OrdinalIgnoreCase) ||
                resourcePath.Equals("Hints.txt", StringComparison.OrdinalIgnoreCase) ||
                resourcePath.Equals("MissionEditorAltSpawnPointGhost.mat", StringComparison.OrdinalIgnoreCase))
                return false;
            return !IncludedResourceFolderNames.Contains(resourceFolder);
'@
Update-EditorSource $importer 'MoveStaleAssets(assets);' @'
if (Application.isBatchMode && Environment.GetEnvironmentVariable("BP_FILL_ONLY") == "1")
                    assets.RemoveAll(a => File.Exists(BlueprinterAssets.ToAbsolutePath(a.DestinationPath)));
                else
                    MoveStaleAssets(assets);
'@
Copy-Item "$PSScriptRoot\LocalPipeline.cs" "$editor\LocalPipeline.cs"
