# Nuclear Option 0.35 local development

The local Unity project lives at `D:\NukOpModding\Blueprinter`. Use `D:\Unity\Editors\6000.3.28f1\Editor\Unity.exe` (revision 8f082d2fe476) to open it. The standalone editor can open the folder directly. Close the editor before batch builds. Git contains only original tools and documentation. Keep original mod work in reviewed source files under original. Add individual permitted assets to the allowlist only after checking their origin and contents. Never push the Unity project, game assemblies, AssetRipper export, caches, logs, bundles, credentials or generated metadata. Cloud work can change sources and scripts. Integration and runtime tests require the licensed local installation.

## Reconstructing the local environment

1. Install [BepInEx 5.4.23.6 win x64](https://github.com/BepInEx/BepInEx/releases/tag/v5.4.23.6) at the game root `D:\SteamLibrary\steamapps\common\Nuclear Option`. Put [Blueprinter_2.2.0.dll](https://github.com/nikkorap/NOBlueprinter-Releases/releases/tag/2.2.0) in BepInEx/plugins once. Check BepInEx/LogOutput.log after starting the game. The original winhttp.dll and changelog.txt are backed up in D:\NukOpModding\OriginalLoader.
2. Use [AssetRipper 2.0.0 Windows x64](https://github.com/AssetRipper/AssetRipper/releases/tag/2.0.0). In Settings select Script Content Level 1 and Script Export Format Decompilation. Load NuclearOption.exe and export all files as a Unity project under D:\NukOpModding\Export035. Wait for Finished post-export. Batch Assets expects Logs\rip.log in D:\NukOpModding and Export035\ExportedProject\Assets. This machine used the local headless interface.
3. Extract [Editor template 0.1.0](https://github.com/nikkorap/NOBlueprinter-Editor/releases/tag/0.1.0) to the project folder. Use the [Editor source at e441cd7](https://github.com/nikkorap/NOBlueprinter-Editor/tree/e441cd74993fbeb87d2ec336a9bde8d788f1758e) as embedded Packages/com.nikkorap.blueprinter (package 0.1.3). Remove the corresponding Git dependency from Packages/manifest.json. This pins the source and allows local changes.
4. The [guide](https://github.com/nikkorap/NOBlueprinter-Editor/blob/main/GUIDE.md) targets Unity 2022. For this Unity 6 project set URP 17.3.0, uGUI 2.0.0 (includes TMP), test-framework 1.6.0. Remove standalone textmeshpro and ide.vscode. Unity upgraded Addressables to 2.10.3, Rider to 3.1.0 and Visual Studio to 2.0.26. Use TMP Essentials only if requested. Never install Examples & Extras. Keep editor scripts in an editor assembly definition to avoid colliding with the game Assembly-CSharp.dll.

## Running the tools locally

From ModSource in PowerShell 7 run one stage at a time, checking D:\NukOpModding\Logs after each. Assemblies is for a fresh project only. Blueprinter requires a three-component package version, so the game label 0.35 becomes 0.35.0.

```powershell
./tools/Build.ps1 Compile
./tools/Build.ps1 Assemblies
./tools/Build.ps1 Compile
./tools/Build.ps1 Assets
./tools/Build.ps1 References
./tools/Build.ps1 Bundle
./tools/Build.ps1 Test
```

References refreshes the Op index, counts missing scripts, then calls the Editor prefab validator where scripts are present. Check the Probe summary and MissingRef messages. Bundle prepares BlueprinterCache/Assetbundles/_donotship. Test builds a plain text asset without gameplay ops. Copy only Builds/Local035Probe_1.0.0.nobp into BepInEx/plugins with the game closed. Launch offline, check the plugin log and LocalLow/Shockfront/NuclearOption/Player.log, then remove the test package before normal play. Any loaded package may affect multiplayer compatibility.

For a real mod, create a unique folder in Assets/Blueprinter/Mods. Use Blueprinter > Mod Builder to select the folder, enter display name and semantic version, and build outside Assets. Keep _donotship locked. Re-export and repeat Project Setup when the game changes.

