using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordMonsterSpawner:MonoBehaviour {
  public int maxMonsters=12;public int zoneLevel=1;public int kingdomTier=1;public string kingdomName="";public string kingdomStatus="Tribal";float kingdomCycleTimer;float kingCheckTimer;float kingRespawnCooldown;public string bossId="";public bool manualWaves;public bool worldBoss;public int worldBossTier=1;public float bossRespawnSeconds=300f;public int bossGuardCount=3;public float bossTerritoryRadius=22f;public string dominantFaction="";public int territoryPressure;public string territoryStatus="Stable";string territoryAttackerFaction="";GameObject territoryMarker;Renderer territoryMarkerRenderer;static readonly List<ShadowLordMonsterSpawner> activeSpawners=new List<ShadowLordMonsterSpawner>();float raidTimer;float defenseSpawnCooldown;readonly List<ShadowLordMonster> territoryDefenders=new List<ShadowLordMonster>();readonly List<ShadowLordMonster> bossGuards=new List<ShadowLordMonster>();GameObject bossTerritoryMarker;ShadowLordMonster activeWorldBoss;float bossRespawnTimer;float timer;float ecologyCycleTimer;float extinctionTimer;float habitatHealth=100f;bool habitatExtinct;string habitatStatus="Thriving";string habitatSaveKey;GameObject habitatNest;Material slimeMat,wolfMat,bossMat;
  void OnEnable(){if(!activeSpawners.Contains(this))activeSpawners.Add(this);}
void OnDisable(){activeSpawners.Remove(this);}
void Awake(){slimeMat=Make(new Color(.2f,.8f,.48f));wolfMat=Make(new Color(.32f,.34f,.39f));bossMat=Make(new Color(.35f,.06f,.12f));}
  void Start(){if(manualWaves)return;if(string.IsNullOrEmpty(kingdomName))kingdomName=name+" Kingdom";habitatSaveKey="shadowlord_habitat_"+name+"_"+Mathf.RoundToInt(transform.position.x)+"_"+Mathf.RoundToInt(transform.position.z);LoadHabitatState();CreateHabitatNest();if(habitatExtinct){CreateTerritoryMarker();return;}if(zoneLevel<=1){for(int i=0;i<7;i++)Spawn("slime");for(int i=0;i<3;i++)Spawn("wolf");}else{for(int i=0;i<5;i++)Spawn(zoneLevel<20?"wolf":"skeleton");if(!string.IsNullOrEmpty(bossId)){SpawnWorldBoss();}}CreateTerritoryMarker();}
  Material Make(Color c){var m=new Material(Shader.Find("Standard"));m.color=c;return m;}
  void NestPiece(Transform root,PrimitiveType type,string partName,Vector3 localPosition,Vector3 scale,Material material){var piece=Part(root,type,partName,localPosition,scale,material);var collider=piece.GetComponent<Collider>();if(collider!=null)Destroy(collider);}
  void CreateHabitatNest(){
   if(habitatNest!=null)return;habitatNest=new GameObject(name+" Monster Nest");habitatNest.transform.position=transform.position;
   string faction=string.IsNullOrEmpty(dominantFaction)?GetFactionForId(GetTerritoryMonsterId()):dominantFaction;
   Color main=faction=="beast"?new Color(.28f,.18f,.1f):faction=="undead"?new Color(.68f,.68f,.58f):faction=="demon"?new Color(.22f,.035f,.045f):new Color(.12f,.48f,.28f);
   Color glow=faction=="beast"?new Color(.75f,.42f,.12f):faction=="undead"?new Color(.55f,.82f,1f):faction=="demon"?new Color(1f,.12f,.035f):new Color(.22f,1f,.58f);
   Material shell=Make(main);Material core=Make(glow);core.EnableKeyword("_EMISSION");core.SetColor("_EmissionColor",glow*1.4f);
   NestPiece(habitatNest.transform,PrimitiveType.Cylinder,"Nest Foundation",new Vector3(0,.12f,0),new Vector3(5.5f,.24f,5.5f),shell);
   if(faction=="beast"){
    for(int i=0;i<4;i++){float angle=i*Mathf.PI*.5f;Vector3 p=new Vector3(Mathf.Cos(angle)*1.7f,.55f,Mathf.Sin(angle)*1.7f);var log=Part(habitatNest.transform,PrimitiveType.Capsule,"Den Timber",p,new Vector3(.28f,.32f,2.3f),shell);log.transform.localRotation=Quaternion.Euler(0,i*90f,90f);Destroy(log.GetComponent<Collider>());}
    NestPiece(habitatNest.transform,PrimitiveType.Sphere,"Den Bedding",new Vector3(0,.38f,0),new Vector3(2.2f,.35f,2.2f),core);
   }else if(faction=="undead"){
    for(int i=0;i<5;i++){float angle=i*Mathf.PI*2f/5f;Vector3 p=new Vector3(Mathf.Cos(angle)*1.8f,.9f,Mathf.Sin(angle)*1.8f);NestPiece(habitatNest.transform,PrimitiveType.Capsule,"Bone Nest Spire",p,new Vector3(.22f,1.8f,.22f),shell);}
    NestPiece(habitatNest.transform,PrimitiveType.Sphere,"Soul Ember",new Vector3(0,.55f,0),new Vector3(1.05f,.75f,1.05f),core);
   }else if(faction=="demon"){
    for(int i=0;i<4;i++){float angle=i*Mathf.PI*.5f;Vector3 p=new Vector3(Mathf.Cos(angle)*1.8f,.8f,Mathf.Sin(angle)*1.8f);var spike=Part(habitatNest.transform,PrimitiveType.Cube,"Abyss Nest Spike",p,new Vector3(.35f,1.7f,.35f),shell);spike.transform.localRotation=Quaternion.Euler(0,i*90f,18f);Destroy(spike.GetComponent<Collider>());}
    NestPiece(habitatNest.transform,PrimitiveType.Sphere,"Abyss Egg",new Vector3(0,.55f,0),new Vector3(1.2f,1.1f,1.2f),core);
   }else{
    NestPiece(habitatNest.transform,PrimitiveType.Sphere,"Slime Nursery Pool",new Vector3(0,.35f,0),new Vector3(2.8f,.35f,2.8f),core);
    for(int i=0;i<3;i++){float angle=i*Mathf.PI*2f/3f;Vector3 p=new Vector3(Mathf.Cos(angle)*1.5f,.7f,Mathf.Sin(angle)*1.5f);NestPiece(habitatNest.transform,PrimitiveType.Sphere,"Slime Nursery Crystal",p,new Vector3(.45f,.9f,.45f),shell);}
   }
   Debug.Log("MONSTER NEST CREATED: "+name+" | faction="+faction);
  }
  void Update(){if(manualWaves)return;if(defenseSpawnCooldown>0f)defenseSpawnCooldown-=Time.deltaTime;if(kingRespawnCooldown>0f)kingRespawnCooldown-=Time.deltaTime;UpdateKingdomDevelopment();UpdateTerritoryRaids();if(!habitatExtinct&&worldBoss&&string.IsNullOrEmpty(bossId)==false){if(activeWorldBoss==null){ClearBossTerritory();bossRespawnTimer+=Time.deltaTime;if(bossRespawnTimer>=bossRespawnSeconds){bossRespawnTimer=0f;SpawnWorldBoss();Debug.Log("WORLD BOSS RESPAWNED: "+bossId);}}}UpdateHabitatEcology();timer+=Time.deltaTime;float spawnInterval=8f+(100f-habitatHealth)*.18f;if(habitatExtinct||habitatHealth<=0f)spawnInterval=999999f;if(timer>spawnInterval){timer=0;if(!habitatExtinct&&CountLocalMonsters()<maxMonsters)Spawn(GetTerritoryMonsterId());}}
  void UpdateHabitatEcology(){ecologyCycleTimer+=Time.deltaTime;if(ecologyCycleTimer<30f)return;ecologyCycleTimer=0f;int population=CountLocalMonsters();if(population==0)habitatHealth-=12f;else if(population<=2)habitatHealth-=7f;else if(population<=4)habitatHealth-=2f;else if(population>=Mathf.CeilToInt(maxMonsters*.75f))habitatHealth+=3f;else habitatHealth+=1f;habitatHealth=Mathf.Clamp(habitatHealth,0f,100f);
  if(habitatHealth<=0f&&population==0&&!habitatExtinct){habitatExtinct=true;extinctionTimer=0f;habitatStatus="Extinct";Debug.Log("HABITAT EXTINCTION: "+name+" | faction="+dominantFaction);}
  if(habitatExtinct){extinctionTimer+=30f;if(extinctionTimer>=90f){habitatExtinct=false;habitatHealth=25f;dominantFaction="slime";territoryPressure=0;territoryStatus="Recolonizing";habitatStatus="Recolonizing";RefreshTerritoryMarker();Debug.Log("HABITAT RECOLONIZATION: "+name+" | pioneer faction=slime");}}else habitatStatus=habitatHealth<20f?"Near extinction":habitatHealth<45f?"Depleted":habitatHealth>80f?"Thriving":"Unstable";
  SaveHabitatState();Debug.Log("HABITAT ECOLOGY: "+name+" | population="+population+" | health="+Mathf.RoundToInt(habitatHealth)+" | "+habitatStatus);}
  void LoadHabitatState(){if(!PlayerPrefs.HasKey(habitatSaveKey+"_health"))return;habitatHealth=PlayerPrefs.GetFloat(habitatSaveKey+"_health",100f);dominantFaction=PlayerPrefs.GetString(habitatSaveKey+"_faction","");zoneLevel=PlayerPrefs.GetInt(habitatSaveKey+"_level",zoneLevel);kingdomTier=PlayerPrefs.GetInt(habitatSaveKey+"_kingdom_tier",kingdomTier);kingdomStatus=PlayerPrefs.GetString(habitatSaveKey+"_kingdom_status",kingdomStatus);maxMonsters=PlayerPrefs.GetInt(habitatSaveKey+"_cap",maxMonsters);territoryStatus=PlayerPrefs.GetString(habitatSaveKey+"_territory","Stable");territoryPressure=PlayerPrefs.GetInt(habitatSaveKey+"_pressure",0);territoryAttackerFaction=PlayerPrefs.GetString(habitatSaveKey+"_attacker","");habitatExtinct=PlayerPrefs.GetInt(habitatSaveKey+"_extinct",0)==1;habitatStatus=PlayerPrefs.GetString(habitatSaveKey+"_status","Thriving");}
  void SaveHabitatState(){if(string.IsNullOrEmpty(habitatSaveKey))return;PlayerPrefs.SetFloat(habitatSaveKey+"_health",habitatHealth);PlayerPrefs.SetString(habitatSaveKey+"_faction",dominantFaction);PlayerPrefs.SetInt(habitatSaveKey+"_level",zoneLevel);PlayerPrefs.SetInt(habitatSaveKey+"_kingdom_tier",kingdomTier);PlayerPrefs.SetString(habitatSaveKey+"_kingdom_status",kingdomStatus);PlayerPrefs.SetInt(habitatSaveKey+"_cap",maxMonsters);PlayerPrefs.SetString(habitatSaveKey+"_territory",territoryStatus);PlayerPrefs.SetInt(habitatSaveKey+"_pressure",territoryPressure);PlayerPrefs.SetString(habitatSaveKey+"_attacker",territoryAttackerFaction);PlayerPrefs.SetInt(habitatSaveKey+"_extinct",habitatExtinct?1:0);PlayerPrefs.SetString(habitatSaveKey+"_status",habitatStatus);PlayerPrefs.Save();}
  void OnDestroy(){SaveHabitatState();}
  void CreateTerritoryMarker(){
territoryMarker=GameObject.CreatePrimitive(PrimitiveType.Cylinder);territoryMarker.name=name+" Territory Control";territoryMarker.transform.position=transform.position+Vector3.up*.045f;territoryMarker.transform.localScale=new Vector3(34f,.05f,34f);territoryMarkerRenderer=territoryMarker.GetComponent<Renderer>();var mat=new Material(Shader.Find("Standard"));mat.EnableKeyword("_EMISSION");territoryMarkerRenderer.sharedMaterial=mat;Destroy(territoryMarker.GetComponent<Collider>());RefreshTerritoryMarker();
  }
void RefreshTerritoryMarker(){if(territoryMarkerRenderer==null)return;string faction=string.IsNullOrEmpty(dominantFaction)?GetFactionForId(GetTerritoryMonsterId()):dominantFaction;Color c=faction=="beast"?new Color(.9f,.62f,.12f):faction=="undead"?new Color(.72f,.82f,.9f):faction=="demon"?new Color(.85f,.12f,.12f):new Color(.18f,.8f,.48f);territoryMarkerRenderer.sharedMaterial.color=new Color(c.r,c.g,c.b,.75f);territoryMarkerRenderer.sharedMaterial.SetColor("_EmissionColor",c*.8f);}
string GetTerritoryMonsterId(){
   if(dominantFaction=="beast")return "wolf";if(dominantFaction=="undead")return "skeleton";if(dominantFaction=="demon")return "abyss_demon";if(dominantFaction=="slime")return "slime";
   return zoneLevel<10?"wolf":zoneLevel<30?"skeleton":"abyss_demon";
  }
  string GetFactionForId(string id){if(id.Contains("wolf"))return "beast";if(id.Contains("skeleton")||id.Contains("guardian"))return "undead";if(id.Contains("demon")||id.Contains("abyss")||id.Contains("king"))return "demon";return "slime";}
  void UpdateTerritoryRaids(){
   raidTimer-=Time.deltaTime;if(raidTimer>0f||CountLocalMonsters()<3)return;
   raidTimer=Random.Range(100f,160f);ShadowLordMonsterSpawner destination=null;float best=180f;
   foreach(var candidate in activeSpawners){if(candidate==null||candidate==this||candidate.manualWaves)continue;string candidateFaction=string.IsNullOrEmpty(candidate.dominantFaction)?candidate.GetFactionForId(candidate.GetTerritoryMonsterId()):candidate.dominantFaction;if(candidateFaction==GetFactionForId(GetTerritoryMonsterId()))continue;float d=Vector3.Distance(transform.position,candidate.transform.position);if(d<best){best=d;destination=candidate;}}
   if(destination==null||CountLocalMonsters()>=maxMonsters)return;
   string id=GetTerritoryMonsterId();string faction=GetFactionForId(id);int count=Mathf.Clamp(2+zoneLevel/25,2,4);
   Vector3 direction=destination.transform.position-transform.position;direction.y=0;if(direction.sqrMagnitude<.1f)return;direction.Normalize();
   int sent=0;for(int i=0;i<count&&CountLocalMonsters()<maxMonsters;i++){var raider=Spawn(id,false);if(raider==null)continue;raider.transform.position=transform.position+direction*18f+new Vector3(Random.Range(-3f,3f),0,Random.Range(-3f,3f));raider.SetRaidTarget(destination.transform.position);sent++;}
   if(sent>0)Debug.Log("TERRITORY RAID: "+faction+" pack sent from "+name+" to "+destination.name+" | group="+sent);
  }
  public bool HasKingAura(ShadowLordMonster member){if(member==null)return false;string faction=member.Faction;foreach(var monster in FindObjectsOfType<ShadowLordMonster>())if(monster!=null&&monster.IsOwnedBy(this)&&monster.EcologyRole=="king"&&monster.Faction==faction&&Vector3.Distance(transform.position,monster.transform.position)<48f)return Vector3.Distance(member.transform.position,monster.transform.position)<=24f;return false;}
  void UpdateKingdomDevelopment(){
   kingdomCycleTimer+=Time.deltaTime;if(kingdomCycleTimer>=180f){kingdomCycleTimer=0f;int population=CountLocalMonsters();if(kingdomTier<5&&population>=kingdomTier*3+3&&habitatHealth>=45f){kingdomTier++;zoneLevel+=2;maxMonsters=Mathf.Min(30,maxMonsters+2);kingdomStatus=kingdomTier>=5?"Empire":kingdomTier>=4?"Kingdom":kingdomTier>=3?"Duchy":kingdomTier>=2?"Chiefdom":"Tribe";habitatHealth=Mathf.Min(100f,habitatHealth+5f);Debug.Log("KINGDOM EXPANSION: "+kingdomName+" reached "+kingdomStatus+" Tier "+kingdomTier);SaveHabitatState();}}
   kingCheckTimer+=Time.deltaTime;if(kingCheckTimer<10f)return;kingCheckTimer=0f;
   string rulerFaction=string.IsNullOrEmpty(dominantFaction)?GetFactionForId(GetTerritoryMonsterId()):dominantFaction;bool hasRuler=false;foreach(var monster in FindObjectsOfType<ShadowLordMonster>())if(monster!=null&&monster.IsOwnedBy(this)&&monster.EcologyRole=="king"&&monster.Faction==rulerFaction&&Vector3.Distance(transform.position,monster.transform.position)<48f){hasRuler=true;break;}
   if(!hasRuler&&kingRespawnCooldown<=0f&&CountLocalMonsters()>=4&&habitatHealth>=35f){ShadowLordMonster heir=null;foreach(var monster in FindObjectsOfType<ShadowLordMonster>()){if(monster==null||!monster.IsOwnedBy(this)||monster.Faction!=rulerFaction||monster.boss||monster.EcologyRole=="king"||Vector3.Distance(transform.position,monster.transform.position)>=48f)continue;if(heir==null||monster.level>heir.level)heir=monster;}if(heir!=null&&heir.level>=10){heir.ApplyEcologyRole("king");kingRespawnCooldown=90f;kingdomStatus="Ruler: "+heir.displayName;Debug.Log("NEW MONSTER KING: "+kingdomName+" is ruled by "+heir.displayName+" | Lv."+heir.level);}}
  }
  public void RegisterTerritoryRaidSuccess(ShadowLordMonsterSpawner target,int kills,string faction){if(target==null)return;target.ApplyTerritoryPressure(faction,kills);}
  void ApplyTerritoryPressure(string faction,int amount){
   if(dominantFaction==faction){territoryPressure=0;territoryAttackerFaction="";territoryStatus="Defended";return;}
   if(territoryAttackerFaction!=faction){territoryAttackerFaction=faction;territoryPressure=0;}
   territoryPressure+=amount;territoryStatus="Under attack: "+faction+" ("+territoryPressure+"/6)";
   Debug.Log(name+" territory pressure "+territoryPressure+"/6 from "+faction);
   if(defenseSpawnCooldown<=0f){SpawnTerritoryDefenders(faction);defenseSpawnCooldown=55f;}
   if(territoryPressure>=6){
    dominantFaction=faction;territoryPressure=0;territoryAttackerFaction="";territoryStatus="Conquered by "+faction;kingdomTier=Mathf.Min(5,kingdomTier+1);kingdomStatus="Conquered territory: "+faction;zoneLevel+=2;maxMonsters=Mathf.Min(30,maxMonsters+3);habitatHealth=Mathf.Min(100f,habitatHealth+15f);habitatStatus="Rebalancing after conquest";
    if(habitatNest!=null)Destroy(habitatNest);habitatNest=null;CreateHabitatNest();RefreshTerritoryMarker();SaveHabitatState();
    Debug.Log("TERRITORY CONQUERED: "+name+" is now controlled by "+faction+"! Nest and future spawns changed faction.");
   }
   SaveHabitatState();
  }
  void SpawnTerritoryDefenders(string attackerFaction){
   if(CountLocalMonsters()>=maxMonsters)return;
   string defenderFaction=string.IsNullOrEmpty(dominantFaction)?GetFactionForId(GetTerritoryMonsterId()):dominantFaction;
   if(defenderFaction==attackerFaction)return;
   string defenderId=GetTerritoryMonsterId();int count=Mathf.Min(2,maxMonsters-CountLocalMonsters());
   for(int i=0;i<count;i++){var guard=Spawn(defenderId,false);if(guard==null)continue;Vector2 offset=Random.insideUnitCircle*5f;guard.transform.position=transform.position+new Vector3(offset.x,0,offset.y);guard.ApplyEcologyRole("territory_guardian");territoryDefenders.Add(guard);}
   Debug.Log("TERRITORY DEFENSE: "+name+" spawned "+count+" defenders against "+attackerFaction);
  }
  void SpawnWorldBoss(){
   activeWorldBoss=Spawn(bossId);
   if(activeWorldBoss==null)return;
   activeWorldBoss.SetWorldBoss(worldBossTier);activeWorldBoss.SetSpawner(this);
   CreateBossTerritory(activeWorldBoss.transform.position);
   string guardId=bossId.Contains("wolf")?"wolf":bossId.Contains("skeleton")||bossId.Contains("guardian")?"skeleton":"demon_guard";
   Vector3[] offsets={new Vector3(7,0,7),new Vector3(-7,0,7),new Vector3(0,0,-9),new Vector3(12,0,-4),new Vector3(-12,0,-4)};
   for(int i=0;i<Mathf.Clamp(bossGuardCount,0,offsets.Length);i++){
    var guard=Spawn(guardId,false);
    if(guard==null)continue;
    guard.transform.position=activeWorldBoss.transform.position+offsets[i];
    guard.ApplyEcologyRole("boss_guard");
    bossGuards.Add(guard);
   }
   Debug.Log("BOSS TERRITORY ACTIVE: "+bossId+" | guards="+bossGuards.Count);
  }
  public void SummonBossReinforcements(Vector3 center,int count){
   string guardId=bossId.Contains("wolf")?"wolf":bossId.Contains("skeleton")||bossId.Contains("guardian")?"skeleton":"demon_guard";
   Vector3[] offsets={new Vector3(9,0,0),new Vector3(-9,0,0),new Vector3(0,0,9),new Vector3(0,0,-9)};
   for(int i=0;i<Mathf.Clamp(count,1,offsets.Length);i++){
    var guard=Spawn(guardId,false);if(guard==null)continue;
    guard.transform.position=center+offsets[i];guard.ApplyEcologyRole("boss_guard");bossGuards.Add(guard);
   }
   Debug.Log("BOSS REINFORCEMENTS SUMMONED: "+bossGuards.Count);
  }
  void CreateBossTerritory(Vector3 center){
   if(bossTerritoryMarker!=null)Destroy(bossTerritoryMarker);
   bossTerritoryMarker=GameObject.CreatePrimitive(PrimitiveType.Cylinder);
   bossTerritoryMarker.name="Boss Territory Boundary";
   bossTerritoryMarker.transform.position=center+Vector3.up*.035f;
   bossTerritoryMarker.transform.localScale=new Vector3(bossTerritoryRadius*2f,.06f,bossTerritoryRadius*2f);
   var renderer=bossTerritoryMarker.GetComponent<Renderer>();
   var markerMat=new Material(Shader.Find("Standard"));markerMat.color=new Color(.38f,.04f,.55f,.28f);
   markerMat.EnableKeyword("_EMISSION");markerMat.SetColor("_EmissionColor",new Color(.32f,.025f,.5f)*.7f);
   renderer.sharedMaterial=markerMat;Destroy(bossTerritoryMarker.GetComponent<Collider>());
  }
  void ClearBossTerritory(){
   for(int i=bossGuards.Count-1;i>=0;i--)if(bossGuards[i]!=null)Destroy(bossGuards[i].gameObject);
   bossGuards.Clear();
   if(bossTerritoryMarker!=null)Destroy(bossTerritoryMarker);
   bossTerritoryMarker=null;
  }
  int CountLocalMonsters(){int count=0;foreach(var m in FindObjectsOfType<ShadowLordMonster>())if(m.IsOwnedBy(this)&&Vector3.Distance(transform.position,m.transform.position)<48f)count++;return count;}
  GameObject Part(Transform parent,PrimitiveType type,string name,Vector3 localPos,Vector3 scale,Material mat){var part=GameObject.CreatePrimitive(type);part.name=name;part.transform.SetParent(parent,false);part.transform.localPosition=localPos;part.transform.localScale=scale;part.GetComponent<Renderer>().sharedMaterial=mat;return part;}
  void BuildSlime(Transform root){
   var eye=Make(new Color(.06f,.025f,.1f));
   Part(root,PrimitiveType.Sphere,"Slime Core",new Vector3(0,.72f,0),new Vector3(1.5f,1.15f,1.35f),slimeMat);
   Part(root,PrimitiveType.Sphere,"Slime Heart",new Vector3(0,.76f,.12f),new Vector3(.48f,.52f,.45f),bossMat);
   Part(root,PrimitiveType.Sphere,"Slime Eye L",new Vector3(-.3f,1.0f,.56f),new Vector3(.16f,.18f,.1f),eye);
   Part(root,PrimitiveType.Sphere,"Slime Eye R",new Vector3(.3f,1.0f,.56f),new Vector3(.16f,.18f,.1f),eye);
   Part(root,PrimitiveType.Sphere,"Slime Crown",new Vector3(0,1.36f,-.04f),new Vector3(.5f,.25f,.5f),slimeMat);
  }
  void BuildWolf(Transform root,bool boss){
   float k=boss?1.35f:1f;var fur=wolfMat;var muzzle=Make(new Color(.38f,.29f,.25f));
   Part(root,PrimitiveType.Capsule,"Wolf Torso",new Vector3(0,.85f,0),new Vector3(.78f,.58f,1.35f)*k,fur);
   Part(root,PrimitiveType.Sphere,"Wolf Head",new Vector3(0,1.15f,.92f*k),new Vector3(.72f,.62f,.72f)*k,fur);
   Part(root,PrimitiveType.Cube,"Wolf Muzzle",new Vector3(0,.99f,1.28f*k),new Vector3(.42f,.25f,.5f)*k,muzzle);
   for(int side=-1;side<=1;side+=2){
    Part(root,PrimitiveType.Cube,"Wolf Ear",new Vector3(side*.24f,1.57f,.82f*k),new Vector3(.19f,.42f,.18f)*k,fur);
    Part(root,PrimitiveType.Sphere,"Wolf Eye",new Vector3(side*.22f,1.23f,1.23f*k),new Vector3(.1f,.1f,.07f)*k,boss?bossMat:slimeMat);
    for(int leg=0;leg<2;leg++)Part(root,PrimitiveType.Capsule,"Wolf Leg",new Vector3(side*.28f,.38f,(leg==0?.72f:-.72f)*k),new Vector3(.22f,.68f,.23f)*k,fur);
   }
   var tail=Part(root,PrimitiveType.Capsule,"Wolf Tail",new Vector3(0,1.05f,-.9f*k),new Vector3(.2f,.2f,.9f)*k,fur);tail.transform.localRotation=Quaternion.Euler(55,0,0);
  }
  void BuildSkeleton(Transform root,bool boss){
   float k=boss?1.35f:1f;var bone=Make(new Color(.78f,.72f,.58f));var dark=Make(new Color(.13f,.1f,.12f));
   Part(root,PrimitiveType.Sphere,"Skeleton Skull",new Vector3(0,1.72f*k,0),new Vector3(.62f,.62f,.52f)*k,bone);
   Part(root,PrimitiveType.Cube,"Skeleton Jaw",new Vector3(0,1.48f*k,.08f),new Vector3(.42f,.16f,.36f)*k,bone);
   for(int side=-1;side<=1;side+=2){Part(root,PrimitiveType.Sphere,"Eye Socket",new Vector3(side*.16f,1.78f*k,.24f),new Vector3(.14f,.16f,.08f)*k,dark);Part(root,PrimitiveType.Capsule,"Rib",new Vector3(side*.19f,1.12f*k,0),new Vector3(.12f,.62f,.12f)*k,bone);Part(root,PrimitiveType.Capsule,"Arm Bone",new Vector3(side*.48f,1.08f*k,0),new Vector3(.13f,.72f,.13f)*k,bone);Part(root,PrimitiveType.Capsule,"Leg Bone",new Vector3(side*.2f,.42f*k,0),new Vector3(.15f,.72f,.15f)*k,bone);}
   Part(root,PrimitiveType.Capsule,"Spine",new Vector3(0,1.05f*k,-.08f),new Vector3(.16f,.95f,.16f)*k,bone);
   Part(root,PrimitiveType.Cube,"Rusty Chest Armor",new Vector3(0,1.15f*k,.12f),new Vector3(.55f,.32f,.16f)*k,Make(new Color(.24f,.22f,.25f)));
  }
  void BuildDemon(Transform root,bool boss){float k=boss?1.45f:1f;var flesh=Make(new Color(.20f,.045f,.075f));var horn=Make(new Color(.10f,.075f,.085f));var flame=Make(new Color(.75f,.12f,.035f));flame.EnableKeyword("_EMISSION");flame.SetColor("_EmissionColor",new Color(1f,.08f,.015f)*2f);Part(root,PrimitiveType.Capsule,"Demon Torso",new Vector3(0,1.05f,0),new Vector3(.95f,1.25f,.62f)*k,flesh);Part(root,PrimitiveType.Sphere,"Demon Skull",new Vector3(0,1.95f,.05f),new Vector3(.78f,.72f,.68f)*k,flesh);Part(root,PrimitiveType.Cube,"Demon Jaw",new Vector3(0,1.68f,.36f),new Vector3(.52f,.22f,.25f)*k,horn);for(int side=-1;side<=1;side+=2){var h=Part(root,PrimitiveType.Capsule,"Demon Horn",new Vector3(side*.27f,2.48f,-.02f),new Vector3(.16f,.58f,.16f)*k,horn);h.transform.localRotation=Quaternion.Euler(0,0,-side*28f);Part(root,PrimitiveType.Sphere,"Demon Eye",new Vector3(side*.19f,2.02f,.37f),new Vector3(.13f,.09f,.07f)*k,flame);Part(root,PrimitiveType.Capsule,"Demon Arm",new Vector3(side*.62f,1.18f,.02f),new Vector3(.24f,.9f,.25f)*k,flesh);Part(root,PrimitiveType.Capsule,"Demon Leg",new Vector3(side*.25f,.42f,-.02f),new Vector3(.25f,.78f,.28f)*k,horn);var wing=Part(root,PrimitiveType.Cube,"Demon Wing",new Vector3(side*.78f,1.55f,-.35f),new Vector3(.12f,1.15f,.85f)*k,horn);wing.transform.localRotation=Quaternion.Euler(0,0,side*28f);}Part(root,PrimitiveType.Sphere,"Demon Core",new Vector3(0,1.28f,.34f),new Vector3(.26f,.30f,.12f)*k,flame);}
  public bool TryBreed(ShadowLordMonster parent,ShadowLordMonster mate){
   if(parent==null||mate==null||CountLocalMonsters()>=maxMonsters)return false;
   if(parent.monsterId!=mate.monsterId||parent==mate)return false;
   Vector3 midpoint=(parent.transform.position+mate.transform.position)*.5f;
   Vector2 offset=Random.insideUnitCircle*2.5f;
   var child=Spawn(parent.monsterId,false);if(child==null)return false;
   child.transform.position=midpoint+new Vector3(offset.x,0,offset.y);
   child.SetSpawner(this);child.SetParents(parent,mate);child.InheritStrength(Mathf.Max(1,Mathf.RoundToInt((parent.level+mate.level)*.5f)-1));
   parent.SetBreedingCooldown();mate.SetBreedingCooldown();
   Debug.Log("MONSTER BREEDING: "+parent.displayName+" + "+mate.displayName+" -> offspring Lv."+child.level);
   return true;
  }
  public ShadowLordMonster Spawn(string id,bool rollRareVariant=true){
   Vector2 r=Random.insideUnitCircle*22f;Vector3 pos=transform.position+new Vector3(r.x,0,r.y);
   bool boss=id.Contains("boss")||id.Contains("guardian")||id=="abyss_demon"||id=="demon_king";
   bool wolf=id=="wolf"||id=="wolf_boss";bool skeleton=id=="skeleton"||id.Contains("guardian");bool demon=id.Contains("demon")||id.Contains("king")||id.Contains("abyss");
   GameObject g=GameObject.CreatePrimitive(PrimitiveType.Capsule);g.name=id;g.transform.position=pos;g.transform.localScale=Vector3.one;
   g.GetComponent<Renderer>().sharedMaterial=wolf?wolfMat:skeleton?Make(new Color(.78f,.72f,.58f)):boss?bossMat:slimeMat;
   if(wolf)BuildWolf(g.transform,boss);else if(skeleton)BuildSkeleton(g.transform,boss);else if(demon)BuildDemon(g.transform,boss);else BuildSlime(g.transform);
   foreach(var c in g.GetComponentsInChildren<Collider>())if(c.gameObject!=g)Destroy(c);
   var m=g.AddComponent<ShadowLordMonster>();
   int lv=id=="slime"?1:wolf?Mathf.Max(3,zoneLevel):Mathf.Max(10,zoneLevel+(boss?5:0));
   int hp=id=="slime"?50:lv*(boss?300:90);
   m.Configure(id,id.Replace("_"," "),lv,hp,id=="slime"?25:lv*(boss?100:40),lv*8,id=="slime"?"slime_gel":wolf?"wolf_fang":"iron_ore",boss);
   m.SetSpawner(this);m.SetNest(transform.position);
   var animator=g.AddComponent<ShadowLordMonsterAnimator>();animator.Configure(id,boss);
   if(!boss){
    int ecologyRoll=Random.Range(0,1000);
    if(id.Contains("wolf")&&ecologyRoll<18)m.ApplyEcologyRole("alpha");
    else if(ecologyRoll<25)m.ApplyEcologyRole("territory_guardian");
   }
   if(rollRareVariant&&!boss){int roll=Random.Range(0,10000);if(roll<25)m.ApplyRareVariant("prismatic");else if(roll<125)m.ApplyRareVariant("ancient");else if(roll<525)m.ApplyRareVariant("elite");}
   return m;
  }
}
}
