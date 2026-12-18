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
./tools/Setup.ps1
./tools/Build.ps1 Compile
./tools/Build.ps1 Assemblies
./tools/EditorCallback.ps1
./tools/Build.ps1 Compile
./tools/Build.ps1 Assets
./tools/RepairAudio.ps1
./tools/Build.ps1 References
./tools/Build.ps1 Bundle
./tools/Build.ps1 Test
```

References refreshes the Op index, counts missing scripts, then calls the Editor prefab validator where scripts are present. Check the Probe summary and MissingRef messages. Bundle prepares BlueprinterCache/Assetbundles/_donotship. Test builds a plain text asset without gameplay ops. Copy only Builds/Local035Probe_1.0.0.nobp into BepInEx/plugins with the game closed. Launch offline, check the plugin log and LocalLow/Shockfront/NuclearOption/Player.log, then remove the test package before normal play. Any loaded package may affect multiplayer compatibility.

For a real mod, create a unique folder in Assets/Blueprinter/Mods. Use Blueprinter > Mod Builder to select the folder, enter display name and semantic version, and build outside Assets. Keep _donotship locked. Re-export and repeat Project Setup when the game changes.


## Unity 6 compatibility and local scope

Run tools/Setup.ps1 against the pinned embedded Editor before opening the project. It installs LocalPipeline.cs and patches the importer and bundle file selection. The three additive terrain scenes are left on disk and excluded from asset-only bundles. The importer accepts the cockpit boot data, two referenced mission images, hints and the alternate spawn material. These resolved 33 missing references. BP_FILL_ONLY=1 is a one-off batch option for filling gaps in an existing import of the same export. Leave it unset for full imports.

After importing assemblies and closing Unity, tools/EditorCallback.ps1 uses Unity's Mono.Cecil package on the generated Editor copy of UniTask.dll. It checks the original SHA-256 and renames only the invalid one-argument particle message that Unity ignores. The runtime DLL stays unchanged. The Editor startup hook invokes UniTask's initializer so that the Workshop UI layout code can schedule a continuation in edit mode. Repeat the callback step after reimporting assemblies for the same game build. Reassess both changes before a game upgrade.

After a full Assets stage, close Unity and run tools/RepairAudio.ps1 before References. It repairs two zero size fields in 126 generated PCM WAV headers. No samples or GUIDs change. The raw export stays unchanged. AssetRipper reported 461 light and 19 decal layout mismatches plus one global settings read error. Successful reference checks do not establish visual fidelity for these components.

The batch Bundle and Test entry points retain one shader variant per graphics platform per pass and shader stage to bound local cache compilation. The local cache is never shipped. Regular Mod Builder calls do not enable this filter. Rebuild normally if testing shaders or changing render settings. Batch launches request three Unity job workers. No system memory settings were changed.

Validation covered 9,522 bundle inputs and all 985 prefabs. The final pass recorded zero missing scripts, unreadable prefabs, missing references or skipped validations. The Op index contains 16 aircraft, 208 weapons and 12 hangar units. Keep the full validation log local.

## Local acceptance test on 18 December 2026

Unity built _donotship (1,711,824,001 bytes) and Local035Probe_1.0.0.nobp (1,016 bytes). Its manifest contains only the probe text and generated patch manifest, with no dependencies. BepInEx-Test.log records Blueprinter 2.2.0 loading local035probe 1.0.0. Player-Test.log records Ready, a running Inverno Highlands free-flight session and a CargoJet1 spawn. Cockpit and taxi clearance were visible. The test package was moved out of plugins after exit. The build remains in D:\NukOpModding\Builds. An access error for Steam Workshop item 3382219608 appeared in the player log. No Workshop files were changed. Multiplayer, flight handling and custom gameplay operations were not tested.

For future local work, search the locked references for CargoJet1 (C-75 Mercator) and QuadVTOL1 (VL-49 Tarantula). The latter references turret_76mm_SideMount and Gun76mm_Guided. The stock mount uses Turret, and both aircraft have WeaponManager. Runtime targeting on a custom Mercator has not been tested.
