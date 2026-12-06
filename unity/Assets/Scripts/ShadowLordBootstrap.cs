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
            BuildPortal(new Vector3(0,0,49),glow,stone);
            var player=BuildHumanoid("Necromancer",new Vector3(0,0,5),true);
            player.tag="Player"; player.AddComponent<CharacterController>();
            player.AddComponent<ShadowLordPlayerController>();
            var combat=player.AddComponent<ShadowLordCombat>();
            var cameraGo=new GameObject("Main Camera"); cameraGo.tag="MainCamera"; var cam=cameraGo.AddComponent<Camera>(); cam.fieldOfView=58; camGoFix(cameraGo,player.transform);
            cameraGo.AddComponent<AudioListener>();
            var game=new GameObject("ShadowLord Game Systems");
            game.AddComponent<ShadowLordGameManager>(); game.AddComponent<ShadowArmyManager>(); game.AddComponent<ShadowLordQuestManager>(); game.AddComponent<ShadowLordWorldManager>(); game.AddComponent<ShadowLordWorldBuilder>(); game.AddComponent<ShadowLordMonsterSpawner>(); game.AddComponent<ShadowLordAudio>();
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
            var robe=Mat(isPlayer?new Color(.10f,.08f,.20f):new Color(.12f,.18f,.15f)); var trim=Mat(new Color(.55f,.38f,.16f)); var skin=Mat(new Color(.72f,.54f,.40f)); var dark=Mat(new Color(.045f,.04f,.07f));
            Primitive(PrimitiveType.Capsule,name+" Robe",p+Vector3.up*1.05f,new Vector3(.9f,1.2f,.62f),robe,root.transform);
            Primitive(PrimitiveType.Sphere,name+" Hood",p+Vector3.up*2.0f,new Vector3(.78f,.9f,.72f),dark,root.transform);
            Primitive(PrimitiveType.Sphere,name+" Face",p+new Vector3(0,1.95f,.28f),new Vector3(.48f,.58f,.2f),skin,root.transform);
            for(int side=-1;side<=1;side+=2) {
                Primitive(PrimitiveType.Capsule,name+" Arm",p+new Vector3(side*.58f,1.05f,0),new Vector3(.22f,.82f,.22f),robe,root.transform);
                Primitive(PrimitiveType.Capsule,name+" Leg",p+new Vector3(side*.23f,.28f,0),new Vector3(.28f,.72f,.3f),dark,root.transform);
                Primitive(PrimitiveType.Sphere,name+" Eye",p+new Vector3(side*.12f,2.0f,.39f),new Vector3(.07f,.06f,.035f),trim,root.transform);
            }
            Primitive(PrimitiveType.Cube,name+" Shoulder Mantle",p+new Vector3(0,1.52f,0),new Vector3(1.35f,.25f,.75f),trim,root.transform);
            foreach(var col in root.GetComponentsInChildren<Collider>()) Destroy(col);
            return root;
        }
        void BuildHUD() {
            var canvasGo=new GameObject("Mobile MMORPG HUD"); var canvas=canvasGo.AddComponent<Canvas>(); canvas.renderMode=RenderMode.ScreenSpaceOverlay; canvasGo.AddComponent<ShadowLordHUD>(); canvasGo.AddComponent<ShadowLordMainMenu>(); canvasGo.AddComponent<CanvasScaler>().uiScaleMode=CanvasScaler.ScaleMode.ScaleWithScreenSize; canvasGo.GetComponent<CanvasScaler>().referenceResolution=new Vector2(1920,1080); canvasGo.AddComponent<GraphicRaycaster>();
            if(!FindObjectOfType<EventSystem>()) new GameObject("EventSystem",typeof(EventSystem),typeof(StandaloneInputModule));
            TextLabel(canvas.transform,"SHADOWLORD  •  ETERNAL KINGDOM",new Vector2(0,.94f),new Vector2(1,.99f),30);
            TextLabel(canvas.transform,"NECROMANCER  Lv. 1     HP 100%     SHADOWS 0",new Vector2(.02f,.87f),new Vector2(.98f,.93f),22);
            TextLabel(canvas.transform,"SHADOW VILLAGE  |  Whispering Forest [LOCKED]",new Vector2(.1f,.04f),new Vector2(.9f,.10f),20);
            TextLabel(canvas.transform,"AUTO HUNT     SHADOW ARMY     INVENTORY     QUESTS",new Vector2(.03f,.12f),new Vector2(.97f,.18f),18);
        }
        static void TextLabel(Transform parent,string value,Vector2 min,Vector2 max,int size) { var go=new GameObject("HUD "+value); go.transform.SetParent(parent,false); var rt=go.AddComponent<RectTransform>(); rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.84f,.61f); }
    }
}