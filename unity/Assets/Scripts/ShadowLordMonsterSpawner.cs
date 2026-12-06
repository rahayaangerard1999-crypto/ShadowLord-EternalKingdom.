using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordMonsterSpawner:MonoBehaviour {
  public int maxMonsters=12;public int zoneLevel=1;public string bossId="";float timer;Material slimeMat,wolfMat,bossMat;
  void Start(){slimeMat=Make(new Color(.2f,.8f,.48f));wolfMat=Make(new Color(.32f,.34f,.39f));bossMat=Make(new Color(.35f,.06f,.12f));if(zoneLevel<=1){for(int i=0;i<7;i++)Spawn("slime");for(int i=0;i<3;i++)Spawn("wolf");}else{for(int i=0;i<5;i++)Spawn(zoneLevel<20?"wolf":"skeleton");if(!string.IsNullOrEmpty(bossId))Spawn(bossId);}}
  Material Make(Color c){var m=new Material(Shader.Find("Standard"));m.color=c;return m;}
  void Update(){timer+=Time.deltaTime;if(timer>8f){timer=0;if(CountLocalMonsters()<maxMonsters)Spawn(zoneLevel<10?"wolf":zoneLevel<30?"skeleton":"abyss_demon");}}
  int CountLocalMonsters(){int count=0;foreach(var m in FindObjectsOfType<ShadowLordMonster>())if(Vector3.Distance(transform.position,m.transform.position)<48f)count++;return count;}
  public void Spawn(string id){Vector2 r=Random.insideUnitCircle*22f;Vector3 pos=transform.position+new Vector3(r.x,0,r.y);bool boss=id.Contains("boss")||id.Contains("guardian")||id=="abyss_demon"||id=="demon_king";GameObject g;
   if(id=="wolf"||id=="wolf_boss"){g=GameObject.CreatePrimitive(PrimitiveType.Capsule);g.transform.localScale=new Vector3(1.1f,.75f,1.7f);g.GetComponent<Renderer>().sharedMaterial=wolfMat;}
   else if(boss){g=GameObject.CreatePrimitive(PrimitiveType.Capsule);g.transform.localScale=new Vector3(1.5f,2.1f,1.2f);g.GetComponent<Renderer>().sharedMaterial=bossMat;}
   else if(id=="skeleton"){g=GameObject.CreatePrimitive(PrimitiveType.Capsule);g.transform.localScale=new Vector3(.8f,1.5f,.8f);g.GetComponent<Renderer>().sharedMaterial=Make(new Color(.78f,.72f,.58f));}
   else{g=GameObject.CreatePrimitive(PrimitiveType.Sphere);g.transform.localScale=Vector3.one*1.4f;g.GetComponent<Renderer>().sharedMaterial=slimeMat;}
   g.name=id;g.transform.position=pos+Vector3.up*(boss?1.1f:.8f);var m=g.AddComponent<ShadowLordMonster>();int lv=id=="slime"?1:id=="wolf"?Mathf.Max(3,zoneLevel):Mathf.Max(10,zoneLevel+(boss?5:0));int hp=id=="slime"?50:lv*(boss?300:90);m.Configure(id,id.Replace("_"," "),lv,hp,id=="slime"?25:lv*(boss?100:40),lv*8,id=="slime"?"slime_gel":id=="wolf"||id=="wolf_boss"?"wolf_fang":"iron_ore",boss);}
 }
}