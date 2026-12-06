using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace ShadowLord.EditorTools
{
    public static class ShadowLordSceneSetup
    {
        private const string SceneFolder = "Assets/Scenes";
        private const string ScenePath = SceneFolder + "/Elarion.unity";

        [MenuItem("ShadowLord/Setup Starting Scene")]
        public static void PrepareScene()
        {
            if (!AssetDatabase.IsValidFolder(SceneFolder))
                AssetDatabase.CreateFolder("Assets", "Scenes");

            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var root = new GameObject("ShadowLord Runtime");
            root.AddComponent<ShadowLordBootstrap>();
            EditorSceneManager.SaveScene(scene, ScenePath);
            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(ScenePath, true)
            };
            AssetDatabase.SaveAssets();
            Debug.Log("ShadowLord: Desa Elarion scene generated.");
        }

        public static void BuildAndroid()
        {
            PrepareScene();
            EditorUserBuildSettings.SwitchActiveBuildTarget(BuildTargetGroup.Android, BuildTarget.Android);
            PlayerSettings.companyName = "ShadowLord Studio";
            PlayerSettings.productName = "ShadowLord Eternal Kingdom";
            PlayerSettings.applicationIdentifier = "com.shadowlord.eternalkingdom";
            PlayerSettings.bundleVersion = "0.1.0";
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;

            var options = new BuildPlayerOptions
            {
                scenes = new[] { ScenePath },
                locationPathName = "build/Android/ShadowLord.apk",
                target = BuildTarget.Android,
                options = BuildOptions.None
            };

            Directory.CreateDirectory("build/Android");
            var report = BuildPipeline.BuildPlayer(options);
            if (report.summary.result != UnityEditor.Build.Reporting.BuildResult.Succeeded)
                throw new System.Exception("ShadowLord Android build failed: " + report.summary.result);
            Debug.Log("ShadowLord APK created: " + options.locationPathName);
        }
    }
}
