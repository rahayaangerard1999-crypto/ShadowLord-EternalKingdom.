using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordWorldBuilder:MonoBehaviour {
  Material[] ground=new Material[6];Material stone,wood,glow,grave;
  void Start(){ground[0]=Make(new Color(.17f,.28f,.19f));ground[1]=Make(new Color(.12f,.24f,.16f));ground[2]=Make(new Color(.23f,.22f,.19f));ground[3]=Make(new Color(.13f,.12f,.18f));ground[4]=Make(new Color(.34f,.31f,.25f));ground[5]=Make(new Color(.19f,.045f,.055f));stone=Make(new Color(.35f,.34f,.36f));wood=Make(new Color(.19f,.12f,.08f));grave=Make(new Color(.25f,.27f,.29f));glow=Make(new Color(.4f,.08f,.72f));for(int i=1;i<6;i++)BuildZone(i);BuildWorldRoads();BuildExplorationSites();BuildResourceNodes();BuildHiddenDungeon();BuildTownNPCs();BuildGuildHall();BuildGuildTerritory();}
  Material Make(Color c){var m=new Material(Shader.Find("Standard"));m.color=c;return m;}
  GameObject Cube(string n,Vector3 p,Vector3 s,Material m){var g=GameObject.CreatePrimitive(PrimitiveType.Cube);g.name=n;g.transform.position=p;g.transform.localScale=s;g.GetComponent<Renderer>().sharedMaterial=m;return g;}
  void BuildZone(int i){var wm=FindObjectOfType<ShadowLordWorldManager>();if(!wm||i>=wm.zones.Length)return;Vector3 c=wm.zones[i].portal;Cube(wm.zones[i].name+" Terrain",c+new Vector3(0,-.35f,0),new Vector3(150,.7f,150),ground[i]);for(int x=-4;x<=4;x++)for(int z=-4;z<=4;z++){Vector3 p=c+new Vector3(x*10,0,z*10);if((x+z+i)%3==0)continue;
    if(i==1){var trunk=GameObject.CreatePrimitive(PrimitiveType.Cylinder);trunk.name="Whispering Ancient";trunk.transform.position=p+Vector3.up*2;trunk.transform.localScale=new Vector3(.7f,2,.7f);trunk.GetComponent<Renderer>().sharedMaterial=wood;var crown=GameObject.CreatePrimitive(PrimitiveType.Sphere);crown.transform.position=p+Vector3.up*5;crown.transform.localScale=Vector3.one*5;crown.GetComponent<Renderer>().sharedMaterial=ground[i];}
    else if(i==2){var g=Cube("Cemetery Tombstone",p+Vector3.up*.8f,new Vector3(1.2f,1.6f,.35f),grave);g.transform.rotation=Quaternion.Euler(0,Random.Range(-12,12),0);}
    else if(i==3){Cube("Abyss Ruin",p+Vector3.up*2,new Vector3(2,4,2),stone);}
    else if(i==4){Cube("Forgotten Kingdom Pillar",p+Vector3.up*3,new Vector3(2,6,2),stone);}
    else {var rock=GameObject.CreatePrimitive(PrimitiveType.Sphere);rock.name="Demon Realm Obsidian";rock.transform.position=p+Vector3.up*1.5f;rock.transform.localScale=new Vector3(3,3,3);rock.GetComponent<Renderer>().sharedMaterial=glow;}
   }
   // Large overlapping region terrain keeps the world continuous; travel between regions is on foot.
   var spawner=new GameObject(wm.zones[i].name+" Monster Spawner");spawner.transform.position=c;var spawn=spawner.AddComponent<ShadowLordMonsterSpawner>();spawn.maxMonsters=6;spawn.zoneLevel=wm.zones[i].monsterLevel;spawn.bossId=i==1?"wolf_boss":i==2?"skeleton_guardian":i==3?"abyss_demon":i==4?"kingdom_guardian":"demon_king";spawn.worldBoss=true;spawn.worldBossTier=i;spawn.bossRespawnSeconds=300f+i*120f;BuildWorldBossAltar(wm.zones[i].name,c+new Vector3(0,0,27));
  }

  void BuildWorldBossAltar(string region,Vector3 center){
   var altar=new GameObject(region+" World Boss Altar");altar.transform.position=center;
   var ring=GameObject.CreatePrimitive(PrimitiveType.Cylinder);ring.name="World Boss Summoning Seal";ring.transform.SetParent(altar.transform,false);ring.transform.localPosition=Vector3.up*.12f;ring.transform.localScale=new Vector3(7f,.18f,7f);ring.GetComponent<Renderer>().sharedMaterial=glow;Destroy(ring.GetComponent<Collider>());
   for(int side=-1;side<=1;side+=2){for(int axis=-1;axis<=1;axis+=2){var pillar=Cube("World Boss Seal Pillar",center+new Vector3(side*5f,1.4f,axis*5f),new Vector3(.7f,2.8f,.7f),stone);pillar.transform.SetParent(altar.transform,true);}}
   var label=GameObject.CreatePrimitive(PrimitiveType.Sphere);label.name="World Boss Beacon";label.transform.SetParent(altar.transform,false);label.transform.localPosition=Vector3.up*3.8f;label.transform.localScale=Vector3.one*.8f;label.GetComponent<Renderer>().sharedMaterial=glow;Destroy(label.GetComponent<Collider>());
  }
  void BuildWorldRoads(){
   var wm=FindObjectOfType<ShadowLordWorldManager>();if(!wm||wm.zones==null||wm.zones.Length<2)return;
   for(int i=0;i<wm.zones.Length-1;i++){
    Vector3 from=wm.zones[i].portal+Vector3.up*.08f;
    Vector3 to=wm.zones[i+1].portal+Vector3.up*.08f;
    Vector3 delta=to-from;float length=delta.magnitude;
    if(length<1f)continue;
    var road=Cube("Open World Road "+wm.zones[i].name+" to "+wm.zones[i+1].name,(from+to)*.5f,new Vector3(8f,.18f,length),stone);
    road.transform.rotation=Quaternion.LookRotation(delta.normalized,Vector3.up);
  }
 }

  void BuildExplorationSites(){
   var wm=FindObjectOfType<ShadowLordWorldManager>();if(!wm||wm.zones==null)return;
   for(int i=1;i<wm.zones.Length;i++){
    Vector3 c=wm.zones[i].portal;
    string site=i==1?"Wolf Hunting Grounds":i==2?"Forgotten Bonefield":i==3?"Abyss Scavenger Flats":i==4?"Fallen Kingdom Battlefield":"Demon Ashlands";
    Vector3 center=c+new Vector3(38,0,-34);
    var marker=GameObject.CreatePrimitive(PrimitiveType.Cylinder);marker.name=site+" Landmark";marker.transform.position=center+Vector3.up*.12f;marker.transform.localScale=new Vector3(12f,.24f,12f);marker.GetComponent<Renderer>().sharedMaterial=i>=3?glow:stone;Destroy(marker.GetComponent<Collider>());
    for(int n=0;n<3;n++){
     Vector3 offset=new Vector3((n-1)*9f,0,(n%2==0?7f:-7f));
     var nest=new GameObject(site+" Roaming Spawn "+(n+1));nest.transform.position=center+offset;
     var spawner=nest.AddComponent<ShadowLordMonsterSpawner>();spawner.maxMonsters=2;spawner.zoneLevel=wm.zones[i].monsterLevel+2;
    }
    var resourcePos=center+new Vector3(0,0,-15);
    BuildResourceNode(site+" Resource Cache",resourcePos,i>=3?"iron_ore":"healing_herb",3,35f,i>=3?new Color(.42f,.43f,.48f):new Color(.18f,.62f,.22f));
   }
  }
  void BuildTownNPCs(){
   BuildTownNPC("Village Merchant",new Vector3(13,0,14.5f),new Color(.16f,.38f,.42f),ShadowLordTownNPC.Service.Merchant);
   BuildTownNPC("Village Blacksmith",new Vector3(-13,0,-1.5f),new Color(.48f,.22f,.12f),ShadowLordTownNPC.Service.Blacksmith);
   BuildTownNPC("Village Storage Keeper",new Vector3(-2,0,17),new Color(.25f,.30f,.48f),ShadowLordTownNPC.Service.Storage);
  }
  void BuildTownNPC(string npcName,Vector3 p,Color outfit,ShadowLordTownNPC.Service service){
   var root=new GameObject(npcName);root.transform.position=p;
   var body=GameObject.CreatePrimitive(PrimitiveType.Capsule);body.name=npcName+" Body";body.transform.SetParent(root.transform,false);body.transform.localPosition=Vector3.up*.95f;body.transform.localScale=new Vector3(.7f,1f,.55f);body.GetComponent<Renderer>().sharedMaterial=Make(outfit);Destroy(body.GetComponent<Collider>());
   var head=GameObject.CreatePrimitive(PrimitiveType.Sphere);head.name=npcName+" Head";head.transform.SetParent(root.transform,false);head.transform.localPosition=Vector3.up*2.05f;head.transform.localScale=Vector3.one*.55f;head.GetComponent<Renderer>().sharedMaterial=Make(new Color(.62f,.43f,.31f));Destroy(head.GetComponent<Collider>());
   var hair=GameObject.CreatePrimitive(PrimitiveType.Sphere);hair.name=npcName+" Hair";hair.transform.SetParent(root.transform,false);hair.transform.localPosition=Vector3.up*2.27f;hair.transform.localScale=new Vector3(.58f,.28f,.58f);hair.GetComponent<Renderer>().sharedMaterial=Make(new Color(.12f,.075f,.045f));Destroy(hair.GetComponent<Collider>());
   var trigger=root.AddComponent<SphereCollider>();trigger.isTrigger=true;trigger.radius=3.5f;trigger.center=Vector3.up;root.AddComponent<ShadowLordTownNPC>().service=service;
  }
    void BuildHiddenDungeon(){
   var wm=FindObjectOfType<ShadowLordWorldManager>();if(!wm||wm.zones.Length<=3)return;
   Vector3 entrance=wm.zones[3].portal+new Vector3(35,0,35);Vector3 room=new Vector3(600,0,600);
   var marker=GameObject.CreatePrimitive(PrimitiveType.Sphere);marker.name="Hidden Dungeon Secret Trigger";marker.transform.position=entrance+Vector3.up*.8f;marker.transform.localScale=Vector3.one*4;marker.GetComponent<Renderer>().enabled=false;var trigger=marker.GetComponent<SphereCollider>();trigger.isTrigger=true;trigger.radius=1.5f;
   var enter=marker.AddComponent<ShadowLordHiddenDungeon>();enter.roomPoint=room;enter.returnPoint=wm.zones[3].portal+new Vector3(35,0,30);enter.requiredLevel=30;
   Cube("Hidden Dungeon Floor",room+new Vector3(0,-.4f,0),new Vector3(52,.8f,52),ground[3]);
   for(int side=-1;side<=1;side+=2){Cube("Hidden Dungeon Wall",room+new Vector3(side*26,4,0),new Vector3(1,8,52),stone);Cube("Hidden Dungeon Wall",room+new Vector3(0,4,side*26),new Vector3(52,8,1),stone);}
   var exit=GameObject.CreatePrimitive(PrimitiveType.Cylinder);exit.name="Hidden Dungeon Exit";exit.transform.position=room+new Vector3(0,1,-21);exit.transform.localScale=new Vector3(4,.5f,4);exit.GetComponent<Renderer>().sharedMaterial=glow;exit.GetComponent<Collider>().isTrigger=true;var exitScript=exit.AddComponent<ShadowLordHiddenDungeon>();exitScript.isExit=true;exitScript.returnPoint=enter.returnPoint;
  }

  void BuildResourceNodes(){
   // Gatherable resources are world objects, not quest rewards. Nodes respawn after collection.
   BuildResourceNode("Village Timber",new Vector3(28,0,24),"wood",3,20,new Color(.34f,.19f,.08f));
   BuildResourceNode("Village Herb Patch",new Vector3(22,0,30),"healing_herb",2,18,new Color(.18f,.62f,.22f));
   var wm=FindObjectOfType<ShadowLordWorldManager>();if(!wm||wm.zones==null)return;
   for(int i=1;i<wm.zones.Length;i++){
    Vector3 c=wm.zones[i].portal;
    BuildResourceNode("Forest Timber",c+new Vector3(-18,0,12),"wood",4,22,new Color(.34f,.19f,.08f));
    BuildResourceNode("Wild Herb",c+new Vector3(17,0,-14),"healing_herb",3,20,new Color(.18f,.62f,.22f));
    BuildResourceNode("Ore Vein",c+new Vector3(-14,0,-18),"iron_ore",3,28,new Color(.42f,.43f,.48f));
   }
  }
  void BuildResourceNode(string nodeName,Vector3 position,string itemId,int yield,float respawn,Color color){
   var root=new GameObject(nodeName);root.transform.position=position;
   var visual=GameObject.CreatePrimitive(itemId=="wood"?PrimitiveType.Cylinder:itemId=="iron_ore"?PrimitiveType.Sphere:PrimitiveType.Capsule);
   visual.name=nodeName+" Visual";visual.transform.SetParent(root.transform,false);visual.transform.localPosition=Vector3.up*(itemId=="wood"?1.1f:.55f);visual.transform.localScale=itemId=="wood"?new Vector3(.65f,1.1f,.65f):itemId=="iron_ore"?new Vector3(1.5f,1.1f,1.3f):new Vector3(.7f,.8f,.7f);
   var mat=new Material(Shader.Find("Standard"));mat.color=color;visual.GetComponent<Renderer>().sharedMaterial=mat;Destroy(visual.GetComponent<Collider>());
   var trigger=root.AddComponent<SphereCollider>();trigger.isTrigger=true;trigger.radius=3f;trigger.center=Vector3.up*.6f;
   var node=root.AddComponent<ShadowLordGatherableNode>();node.itemId=itemId;node.yieldAmount=yield;node.respawnSeconds=respawn;
  }

 }
}