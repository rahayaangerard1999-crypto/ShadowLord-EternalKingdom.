using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;
namespace ShadowLord.EditorTools {
    public static class UnityProjectSetup {
        [MenuItem("ShadowLord/Generate Shadow Village Scene")]
        public static void GenerateScene() {
            PlayerSettings.companyName = "ShadowLord Studio";
            PlayerSettings.productName = "ShadowLord: Eternal Kingdom";
            PlayerSettings.applicationIdentifier = "com.shadowlord.eternalkingdom";
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.Android.minSdkVersion = AndroidSdkVersions.AndroidApiLevel26;
            PlayerSettings.Android.targetSdkVersion = AndroidSdkVersions.AndroidApiLevel35;
            var scene=EditorSceneManager.NewScene(NewSceneSetup.DefaultGameObjects,NewSceneMode.Single);
            var root=new GameObject("ShadowLordBootstrap");
            root.AddComponent<ShadowLord.ShadowLordBootstrap>();
            const string folder="Assets/Scenes";
            if(!AssetDatabase.IsValidFolder(folder)) AssetDatabase.CreateFolder("Assets","Scenes");
            EditorSceneManager.SaveScene(scene,folder+"/ShadowVillage.unity");
            EditorBuildSettings.scenes=new[]{new EditorBuildSettingsScene(folder+"/ShadowVillage.unity",true)};
            AssetDatabase.SaveAssets();
            Debug.Log("Shadow Village scene generated and added to Build Settings. Android Player Settings configured.");
        }
    }
}