using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordMonsterSpawner:MonoBehaviour {
  public int maxMonsters=12;float timer;Material slimeMat,wolfMat,skeletonMat,bossMat;
  void Start(){slimeMat=Make(new Color(.2f,.8f,.48f));wolfMat=Make(new Color(.32f,.34f,.39f));skeletonMat=Make(new Color(.78f,.72f,.58f));bossMat=Make(new Color(.35f,.06f,.12f));for(int i=0;i<7;i++)Spawn("slime");for(int i=0;i<3;i++)Spawn("wolf");}
  Material Make(Color c){var m=new Material(Shader.Find("Standard"));m.color=c;return m;}
  void Update(){timer+=Time.deltaTime;if(timer>8f){timer=0;if(FindObjectsOfType<ShadowLordMonster>().Length<maxMonsters)Spawn(Random.value>.5f?"slime":"wolf");}}
  public void Spawn(string id){Vector2 r=Random.insideUnitCircle*22f;Vector3 pos=transform.position+new Vector3(r.x,0,r.y);GameObject g;
   if(id=="wolf"||id=="wolf_boss"){g=GameObject.CreatePrimitive(PrimitiveType.Capsule);g.transform.localScale=new Vector3(1.1f,.75f,1.7f);g.GetComponent<Renderer>().material=wolfMat;}
   else if(id=="skeleton_guardian"||id=="abyss_demon"||id=="demon_king"){g=GameObject.CreatePrimitive(PrimitiveType.Capsule);g.transform.localScale=new Vector3(1.5f,2.1f,1.2f);g.GetComponent<Renderer>().material=bossMat;}
   else{g=GameObject.CreatePrimitive(PrimitiveType.Sphere);g.transform.localScale=Vector3.one*1.4f;g.GetComponent<Renderer>().material=slimeMat;}
   g.name=id;g.transform.position=pos+Vector3.up*.8f;var m=g.AddComponent<ShadowLordMonster>();int lv=id=="slime"?1:id=="wolf"?3:Mathf.Max(10,ShadowLordGameManager.Instance != null ? ShadowLordGameManager.Instance.data.level : 10);m.Configure(id,id.Replace("_"," "),lv,id=="slime"?50:lv*90,id=="slime"?25:lv*40,lv*8,id=="slime"?"slime_gel":id=="wolf"?"wolf_fang":"iron_ore",id.Contains("boss")||id=="demon_king");}
 }
}