using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;

namespace ShadowLord {
    public sealed class ShadowLordBootstrap : MonoBehaviour {
        static Material Mat(Color c, float metallic=0f) { var m=new Material(Shader.Find("Universal Render Pipeline/Lit") ?? Shader.Find("Standard")); m.color=c; m.SetFloat("_Metallic",metallic); return m; }
        static GameObject Primitive(PrimitiveType type,string name,Vector3 pos,Vector3 scale,Material mat,Transform parent=null) {
            var g=GameObject.CreatePrimitive(type); g.name=name; g.transform.position=pos; g.transform.localScale=scale; if(mat) g.GetComponent<Renderer>().sharedMaterial=mat; if(parent) g.transform.SetParent(parent,true); return g;
        }
        void Start() {
            Application.targetFrameRate=60;
            QualitySettings.vSyncCount=0;
            RenderSettings.ambientLight=new Color(.48f,.51f,.60f);
            RenderSettings.fog=true; RenderSettings.fogColor=new Color(.15f,.19f,.24f); RenderSettings.fogDensity=.006f;
            var sun=new GameObject("Kingdom Sun").AddComponent<Light>(); sun.type=LightType.Directional; sun.intensity=1.25f; sun.transform.rotation=Quaternion.Euler(48,-32,0); sun.shadows=LightShadows.Soft;
            var grass=Mat(new Color(.17f,.28f,.19f)); var stone=Mat(new Color(.39f,.40f,.39f)); var wall=Mat(new Color(.48f,.39f,.29f)); var roof=Mat(new Color(.20f,.10f,.09f)); var wood=Mat(new Color(.22f,.13f,.08f)); var water=Mat(new Color(.08f,.42f,.58f),.35f); var glow=Mat(new Color(.43f,.20f,.85f),.2f); glow.EnableKeyword("_EMISSION"); glow.SetColor("_EmissionColor",new Color(.22f,.05f,.9f)*2f);
            Primitive(PrimitiveType.Cube,"Shadow Village Ground",new Vector3(0,-.25f,0),new Vector3(120,.5f,120),grass);
            Primitive(PrimitiveType.Cube,"Village Square",new Vector3(0,.02f,0),new Vector3(20,.12f,18),stone);
            Primitive(PrimitiveType.Cube,"North Road",new Vector3(0,.02f,16),new Vector3(5,.13f,34),stone);
            BuildHouse("Royal Hall",new Vector3(0,0,-17),new Vector3(12,7,8),wall,roof,wood);
            BuildHouse("Blacksmith",new Vector3(-13,0,-5),new Vector3(7,4,6),wall,roof,wood);
            BuildHouse("Tavern",new Vector3(13,0,-5),new Vector3(7,4,6),Mat(new Color(.40f,.48f,.49f)),roof,wood);
            BuildHouse("Hunter Lodge",new Vector3(-13,0,10),new Vector3(7,4,6),wall,Mat(new Color(.15f,.18f,.24f)),wood);
            BuildHouse("Market",new Vector3(13,0,10),new Vector3(7,4,6),wall,roof,wood);
            Primitive(PrimitiveType.Cylinder,"Fountain Stone",new Vector3(0,.35f,0),new Vector3(4.2f,.6f,4.2f),stone);
            Primitive(PrimitiveType.Cylinder,"Fountain Water",new Vector3(0,.69f,0),new Vector3(3.7f,.08f,3.7f),water);
            Primitive(PrimitiveType.Cylinder,"Fountain Spire",new Vector3(0,1.35f,0),new Vector3(.5f,1.3f,.5f),stone);
            for(int x=-7;x<=7;x++) for(int z=0;z<8;z++) if((x*7+z*11)%3!=0) BuildTree(new Vector3(x*5f,0,25+z*5f),wood,grass);
            // Forest travel is now intended to be continuous; no portal is spawned in the starting village.
            var player=BuildHumanoid("Adventurer",new Vector3(0,0,5),true);
            player.tag="Player"; player.AddComponent<CharacterController>();
            player.AddComponent<ShadowLordPlayerController>();
            var combat=player.AddComponent<ShadowLordCombat>();
            var cameraGo=new GameObject("Main Camera"); cameraGo.tag="MainCamera"; var cam=cameraGo.AddComponent<Camera>(); cam.fieldOfView=58; camGoFix(cameraGo,player.transform);
            cameraGo.AddComponent<AudioListener>();
            var game=new GameObject("ShadowLord Game Systems");
            game.AddComponent<ShadowLordGameManager>(); game.AddComponent<ShadowLordClassProgression>(); game.AddComponent<ShadowArmyManager>(); game.AddComponent<ShadowLordQuestManager>(); game.AddComponent<ShadowLordHiddenQuestManager>(); game.AddComponent<ShadowLordCycleQuestManager>(); game.AddComponent<ShadowLordInvasionManager>(); game.AddComponent<ShadowLordGuildManager>(); game.AddComponent<ShadowLordWorldManager>(); game.AddComponent<ShadowLordWorldBuilder>(); game.AddComponent<ShadowLordMonsterSpawner>(); game.AddComponent<ShadowLordAudio>();
            var actions=new GameObject("Mobile Actions"); actions.AddComponent<ShadowLordMobileActions>().combat=combat;
            BuildHUD();
        }
        static void camGoFix(GameObject camera,Transform target) { var follow=camera.AddComponent<ThirdPersonCamera>(); follow.target=target; camera.transform.position=target.position+new Vector3(0,8,-10); camera.transform.LookAt(target.position+Vector3.up*1.2f); }
        void BuildHouse(string n,Vector3 p,Vector3 s,Material w,Material r,Material wood) {
            Primitive(PrimitiveType.Cube,n+" Walls",p+Vector3.up*s.y*.5f,s,w);
            Primitive(PrimitiveType.Cube,n+" Roof",p+Vector3.up*(s.y+.35f),new Vector3(s.x+1,.7f,s.z+1),r);
            Primitive(PrimitiveType.Cube,n+" Door",p+new Vector3(0,1.2f,s.z*.5f+.06f),new Vector3(1.25f,2.4f,.16f),wood);
            for(int side=-1;side<=1;side+=2) Primitive(PrimitiveType.Cube,n+" Window",p+new Vector3(side*s.x*.28f,2.1f,s.z*.5f+.08f),new Vector3(.9f,1f,.12f),Mat(new Color(.12f,.35f,.48f)));
        }
        void BuildTree(Vector3 p,Material trunk,Material leaves) {
            Primitive(PrimitiveType.Cylinder,"Ancient Tree Trunk",p+Vector3.up*1.3f,new Vector3(.55f,2.6f,.55f),trunk);
            Primitive(PrimitiveType.Sphere,"Tree Crown",p+Vector3.up*3.3f,new Vector3(3.2f,3.8f,3.2f),leaves);
            Primitive(PrimitiveType.Sphere,"Tree Crown Upper",p+Vector3.up*4.5f,new Vector3(2.3f,2.8f,2.3f),leaves);
        }
        void BuildPortal(Vector3 p,Material magic,Material stone) {
            Primitive(PrimitiveType.Cylinder,"Whispering Forest Portal Pillar L",p+new Vector3(-2,2,0),new Vector3(.6f,4,.6f),stone);
            Primitive(PrimitiveType.Cylinder,"Whispering Forest Portal Pillar R",p+new Vector3(2,2,0),new Vector3(.6f,4,.6f),stone);
            Primitive(PrimitiveType.Cube,"Portal Header",p+new Vector3(0,4,0),new Vector3(4.6f,.6f,.7f),stone);
            Primitive(PrimitiveType.Quad,"Portal Veil",p+new Vector3(0,2,.1f),new Vector3(3.7f,3.7f,1),magic);
            var gate=Primitive(PrimitiveType.Cylinder,"Whispering Forest Gate Trigger",p+new Vector3(0,.4f,0),new Vector3(5,.8f,5),magic);gate.GetComponent<Collider>().isTrigger=true;gate.AddComponent<ShadowLordPortal>().destinationIndex=1;
        }
        public static GameObject BuildHumanoid(string name,Vector3 p,bool isPlayer) {
            var root=new GameObject(name); root.transform.position=p;
            var robe=Mat(isPlayer?new Color(.075f,.045f,.15f):new Color(.12f,.18f,.15f));
            var trim=Mat(new Color(.66f,.39f,.12f),.55f);
            var skin=Mat(new Color(.64f,.43f,.31f));
            var dark=Mat(new Color(.025f,.018f,.045f));
            var leather=Mat(new Color(.12f,.065f,.045f));
            var metal=Mat(new Color(.22f,.24f,.31f),.8f);
            var violet=Mat(new Color(.42f,.12f,.9f)); violet.EnableKeyword("_EMISSION"); violet.SetColor("_EmissionColor",new Color(.32f,.04f,1f)*2.8f);
            // Layered robe and split lower cloak create a readable RPG silhouette.
            Primitive(PrimitiveType.Capsule,name+" Body Armor",p+Vector3.up*1.12f,new Vector3(.72f,1.05f,.53f),robe,root.transform);
            Primitive(PrimitiveType.Cube,name+" Chest Plate",p+new Vector3(0,1.48f,.27f),new Vector3(.72f,.57f,.13f),metal,root.transform);
            Primitive(PrimitiveType.Cube,name+" Chest Sigil",p+new Vector3(0,1.48f,.35f),new Vector3(.17f,.28f,.035f),violet,root.transform);
            var cloak=Primitive(PrimitiveType.Cube,name+" Long Back Cloak",p+new Vector3(0,.88f,-.34f),new Vector3(.94f,1.65f,.12f),dark,root.transform);
            cloak.transform.localRotation=Quaternion.Euler(8,0,0);
            Primitive(PrimitiveType.Cube,name+" Waist Belt",p+new Vector3(0,.82f,.02f),new Vector3(.78f,.14f,.58f),leather,root.transform);
            Primitive(PrimitiveType.Cube,name+" Belt Clasp",p+new Vector3(0,.83f,.32f),new Vector3(.16f,.16f,.045f),trim,root.transform);
            // Hood, face shadow, eye glow and pointed crown.
            Primitive(PrimitiveType.Sphere,name+" Hood",p+Vector3.up*2.12f,new Vector3(.77f,.83f,.72f),dark,root.transform);
            Primitive(PrimitiveType.Sphere,name+" Face",p+new Vector3(0,2.02f,.28f),new Vector3(.43f,.53f,.18f),skin,root.transform);
            Primitive(PrimitiveType.Cube,name+" Hood Brow",p+new Vector3(0,2.28f,.36f),new Vector3(.62f,.13f,.22f),dark,root.transform);
            for(int side=-1;side<=1;side+=2){
                Primitive(PrimitiveType.Sphere,name+" Arcane Eye",p+new Vector3(side*.13f,2.07f,.39f),new Vector3(.075f,.055f,.035f),violet,root.transform);
                Primitive(PrimitiveType.Sphere,name+" Shoulder Pauldron",p+new Vector3(side*.49f,1.62f,0),new Vector3(.42f,.3f,.48f),metal,root.transform);
                Primitive(PrimitiveType.Cube,name+" Robe Trim",p+new Vector3(side*.31f,.43f,.03f),new Vector3(.12f,.78f,.56f),trim,root.transform);
            }
            // Pivoted limbs: simple rig points allow readable walk motion now.
            var leftArm=new GameObject(name+" Left Arm Pivot").transform;leftArm.SetParent(root.transform,false);leftArm.localPosition=new Vector3(-.48f,1.55f,0);
            var rightArm=new GameObject(name+" Right Arm Pivot").transform;rightArm.SetParent(root.transform,false);rightArm.localPosition=new Vector3(.48f,1.55f,0);
            foreach(var pair in new[]{new System.Tuple<Transform,int>(leftArm,-1),new System.Tuple<Transform,int>(rightArm,1)}){
                var arm=Primitive(PrimitiveType.Capsule,name+" Sleeve",p+pair.Item1.localPosition+Vector3.down*.34f,new Vector3(.24f,.65f,.25f),robe,pair.Item1);
                Primitive(PrimitiveType.Sphere,name+" Glove",p+pair.Item1.localPosition+Vector3.down*.69f,new Vector3(.22f,.2f,.22f),leather,pair.Item1);
            }
            var leftLeg=new GameObject(name+" Left Leg Pivot").transform;leftLeg.SetParent(root.transform,false);leftLeg.localPosition=new Vector3(-.22f,.48f,0);
            var rightLeg=new GameObject(name+" Right Leg Pivot").transform;rightLeg.SetParent(root.transform,false);rightLeg.localPosition=new Vector3(.22f,.48f,0);
            foreach(var leg in new[]{leftLeg,rightLeg}){
                Primitive(PrimitiveType.Capsule,name+" Trouser",p+leg.localPosition+Vector3.down*.19f,new Vector3(.25f,.55f,.29f),dark,leg);
                Primitive(PrimitiveType.Cube,name+" Boot",p+leg.localPosition+new Vector3(0,-.48f,.09f),new Vector3(.32f,.2f,.48f),leather,leg);
                Primitive(PrimitiveType.Cube,name+" Boot Buckle",p+leg.localPosition+new Vector3(0,-.37f,.31f),new Vector3(.18f,.07f,.035f),trim,leg);
            }
            // Signature staff carried at the right side.
            var staff=Primitive(PrimitiveType.Cylinder,name+" Soul Staff",p+new Vector3(.9f,1.12f,.05f),new Vector3(.075f,1.25f,.075f),leather,root.transform);
            staff.transform.localRotation=Quaternion.Euler(0,0,-8);
            Primitive(PrimitiveType.Sphere,name+" Staff Soul",p+new Vector3(.98f,1.82f,.05f),new Vector3(.25f,.25f,.25f),violet,root.transform);
            Primitive(PrimitiveType.Cube,name+" Shoulder Mantle",p+new Vector3(0,1.72f,0),new Vector3(1.18f,.16f,.68f),trim,root.transform);
            foreach(var col in root.GetComponentsInChildren<Collider>()) Destroy(col);
            var anim=root.AddComponent<ShadowLordCharacterAnimator>();anim.leftArm=leftArm;anim.rightArm=rightArm;anim.leftLeg=leftLeg;anim.rightLeg=rightLeg;anim.cloak=cloak.transform;
            return root;
        }
        void BuildHUD() {
            var canvasGo=new GameObject("Mobile MMORPG HUD"); var canvas=canvasGo.AddComponent<Canvas>(); canvas.renderMode=RenderMode.ScreenSpaceOverlay; canvasGo.AddComponent<ShadowLordHUD>(); canvasGo.AddComponent<ShadowLordMainMenu>(); canvasGo.AddComponent<ShadowLordArmyPanel>(); canvasGo.AddComponent<ShadowLordInventoryPanel>(); canvasGo.AddComponent<ShadowLordSkillTreePanel>(); canvasGo.AddComponent<ShadowLordTownServiceUI>(); canvasGo.AddComponent<ShadowLordGuildUI>(); canvasGo.AddComponent<CanvasScaler>().uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize; canvasGo.GetComponent<CanvasScaler>().referenceResolution=new Vector2(1920,1080); canvasGo.AddComponent<GraphicRaycaster>();
            if(!FindObjectOfType<EventSystem>()) new GameObject("EventSystem",typeof(EventSystem),typeof(StandaloneInputModule));
            TextLabel(canvas.transform,"SHADOWLORD  •  ETERNAL KINGDOM",new Vector2(0,.94f),new Vector2(1,.99f),30);
            TextLabel(canvas.transform,"ADVENTURER  Lv. 1     HP 100%     CLASS NOT AWAKENED",new Vector2(.02f,.87f),new Vector2(.98f,.93f),22);
            TextLabel(canvas.transform,"HIDDEN QUEST: Explore secret locations",new Vector2(.02f,.78f),new Vector2(.98f,.84f),18);
            TextLabel(canvas.transform,"DAILY 0/3 | WEEKLY 0/3 | SECRET BOSS",new Vector2(.02f,.71f),new Vector2(.98f,.77f),16);
            TextLabel(canvas.transform,"WORLD EVENT: Preparing invasion",new Vector2(.02f,.65f),new Vector2(.98f,.70f),16);
            TextLabel(canvas.transform,"GUILD: Visit the Guild Hall",new Vector2(.02f,.59f),new Vector2(.98f,.64f),16);
            TextLabel(canvas.transform,"DESA PEMUTIH  |  Whispering Forest [EXPLORE BY ROAD]",new Vector2(.1f,.04f),new Vector2(.9f,.10f),20);
            TextLabel(canvas.transform,"AUTO HUNT     SHADOW ARMY     INVENTORY     QUESTS",new Vector2(.03f,.12f),new Vector2(.97f,.18f),18);
        }
        static void TextLabel(Transform parent,string value,Vector2 min,Vector2 max,int size) { var go=new GameObject("HUD "+value); go.transform.SetParent(parent,false); var rt=go.AddComponent<RectTransform>(); rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.84f,.61f); }
    }
}