using System;
using System.IO;
using UnityEditor;
using UnityEngine;

namespace Blueprinter {
    // Only these two standalone batch entry points have no user-authored shaders.
    public sealed class PlaceholderShaders : UnityEditor.Build.IPreprocessShaders {
        public int callbackOrder => int.MaxValue;
        public void OnProcessShader(Shader shader, UnityEditor.Rendering.ShaderSnippetData snippet,
            System.Collections.Generic.IList<UnityEditor.Rendering.ShaderCompilerData> data) {
            if (!LocalPipeline.PlaceholderBuild) return;
            var platforms = new System.Collections.Generic.HashSet<UnityEditor.Rendering.ShaderCompilerPlatform>();
            for (int i=data.Count-1; i>=0; --i)
                if (!platforms.Add(data[i].shaderCompilerPlatform)) data.RemoveAt(i);
        }
    }

    public static class LocalPipeline {
        const string Game = @"D:\SteamLibrary\steamapps\common\Nuclear Option\NuclearOption.exe";
        const string Export = "D:/NukOpModding/Export035/ExportedProject/Assets";
        const string Output = "D:/NukOpModding/Builds";
        const string Mod = "Local035Probe";

        // The game build of UniTask has no Editor startup hook. FixLayout runs in edit mode.
        [InitializeOnLoadMethod]
        static void InitializeEditorTasks() {
            var helper = Type.GetType("Cysharp.Threading.Tasks.PlayerLoopHelper, UniTask", false);
            if (helper == null || EditorApplication.isPlayingOrWillChangePlaymode) return;
            var init = helper.GetMethod("Init", System.Reflection.BindingFlags.Static |
                System.Reflection.BindingFlags.NonPublic | System.Reflection.BindingFlags.Public);
            if (init != null) init.Invoke(null, null);
        }

        public static void Assemblies() {
            if (!GameAssemblies.TryGetManagedFolder(Game, out var managed))
                throw new FileNotFoundException(Game);
            EditorPrefs.SetString(BlueprinterSettings.GameExecutablePrefsKey, Game);
            GameAssemblies.Import(managed, "0.35.0");
        }
        public static void Assets() {
            if (!GameAssemblies.IsInstalled || !AssetRipperImporter.IsAssetsFolder(Export))
                throw new InvalidOperationException("Check generated package and export.");
            AssetRipperImporter.Import(Export);
            AssetDatabase.SaveAssets();
        }
        public static void References() {
            OpReferenceIndex.Refresh();
            AssetDatabase.SaveAssets();
            var paths = BlueprinterAssets.GetGameAssetPaths();
            int prefabs=0, missing=0, scripts=0, refs=0, skipped=0;
            foreach (var path in paths) {
                if (!path.EndsWith(".prefab", StringComparison.OrdinalIgnoreCase)) continue;
                var root = AssetDatabase.LoadAssetAtPath<GameObject>(path);
                if (!root) { missing++; Debug.LogWarning("Unreadable " + path); continue; }
                prefabs++;
                int before = scripts;
                foreach (var t in root.GetComponentsInChildren<Transform>(true))
                    scripts += GameObjectUtility.GetMonoBehavioursWithMissingScriptCount(t.gameObject);
                if (before==scripts) refs += PrefabMissingReferenceChecker.ValidatePrefab(root);
                else { skipped++; Debug.LogWarning("Missing scripts in " + path); }
            }
            Debug.Log($"Probe: assets={paths.Length} prefabs={prefabs} unreadable={missing} missingScripts={scripts} missingRefs={refs} skippedValidation={skipped}");
            if (prefabs==0 || missing>0) throw new InvalidDataException("Check prefabs");
        }
        internal static bool PlaceholderBuild;
        public static void Bundle() {
            PlaceholderBuild=true;
            try { ModBuilder.BuildGameAssets(); }
            finally { PlaceholderBuild=false; }
        }
        public static void Test() {
            string folder = BlueprinterSettings.ModRootFolder + "/" + Mod;
            Directory.CreateDirectory(folder);
            File.WriteAllText(folder + "/Local035Probe.txt", "Local Unity 6 package test. No gameplay changes.");
            AssetDatabase.Refresh();
            Directory.CreateDirectory(Output);
            PlaceholderBuild=true;
            try { ModBuilder.Build(Mod, Mod, "1.0.0", Output); }
            finally { PlaceholderBuild=false; }
        }
    }
}
