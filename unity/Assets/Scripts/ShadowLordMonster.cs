using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordMonster:MonoBehaviour {
  static readonly List<ShadowLordMonster> activeMonsters=new List<ShadowLordMonster>();
  void OnEnable(){if(!activeMonsters.Contains(this))activeMonsters.Add(this);}
  void OnDisable(){activeMonsters.Remove(this);}
  public string monsterId="slime"; public string displayName="Forest Slime"; public int level=1,maxHp=50,xpReward=25,coinReward=8; public string dropId="slime_gel"; public int dropAmount=1; public bool boss=false; public bool secretBoss=false; public bool worldBoss=false; public int worldBossTier=0; public string variantId=""; public string ecologyRole=""; public int CurrentHp=>hp; public string EcologyRole=>ecologyRole; public string Faction=>GetFaction(); public bool CanBeExtracted=>!boss||hp<=Mathf.CeilToInt(maxHp*.25f);
  int hp; bool dying; bool monsterKill; bool playerContributed;bool environmentalDeath; float attackTimer; Transform target; ShadowLordMonster targetMonster; float monsterScanTimer; ShadowArmyManager.Shadow lastShadowAttacker; float poisonTimer; float habitatLeash=24f; int poisonTicks; int poisonDamage; ShadowArmyManager.Shadow poisonAttacker; int huntXp; int monsterKills; float hunger=100f;float hungerTick;float starvationTick;float breedingTimer; float breedingCooldown; bool isJuvenile; float juvenileAge; ShadowLordMonster parentA; ShadowLordMonster parentB; Vector3 homePosition; bool hasNest; float nestHealTimer; Vector3 wanderTarget; float wanderTimer; float wanderPause; ShadowLordMonsterSpawner ownerSpawner; Vector3 raidTargetPosition; bool isRaiding; bool raidReached; int raidKills; bool bossEnraged; bool bossSummoned; float bossSpecialTimer=8f; float bossWarningTimer; Vector3 bossWarningPosition; GameObject bossWarning; string bossAttackKind="slam"; float bossAttackRadius=5.5f; int bossAttackDamage=36;
  public void Configure(string id,string title,int lv,int health,int xp,int coins,string drop,bool isBoss=false){monsterId=id;displayName=title;level=lv;maxHp=health;hp=health;xpReward=xp;coinReward=coins;dropId=drop;boss=isBoss;}
  void Start(){hp=maxHp;breedingTimer=Random.Range(35f,75f);if(!hasNest)homePosition=transform.position;if(boss)habitatLeash=48f;ChooseWanderTarget();var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
  public void SetSpawner(ShadowLordMonsterSpawner spawner){ownerSpawner=spawner;}
  public void SetNest(Vector3 position){homePosition=position;hasNest=true;}
  public bool IsOwnedBy(ShadowLordMonsterSpawner spawner){return ownerSpawner==spawner;}
public void SetRaidTarget(Vector3 destination){raidTargetPosition=destination;isRaiding=true;raidReached=false;raidKills=0;habitatLeash=100f;}
public bool IsRaiding=>isRaiding;
void RegisterRaidKill(ShadowLordMonster victim){if(!isRaiding||victim==null||victim.ownerSpawner==ownerSpawner)return;raidKills++;if(raidKills>=3){isRaiding=false;if(ownerSpawner!=null)ownerSpawner.RegisterTerritoryRaidSuccess(victim.ownerSpawner,raidKills,GetFaction());}}
  void ChooseWanderTarget(){Vector2 offset=Random.insideUnitCircle*9f;wanderTarget=homePosition+new Vector3(offset.x,0,offset.y);wanderTimer=Random.Range(3f,6f);}
  void FaceDirection(Vector3 direction){direction.y=0;if(direction.sqrMagnitude>.01f)transform.rotation=Quaternion.Slerp(transform.rotation,Quaternion.LookRotation(direction),Time.deltaTime*5f);}
  float GetAggroRange(){
   float range=boss?26f:monsterId.Contains("wolf")?16f:monsterId.Contains("demon")||monsterId.Contains("abyss")?14f:monsterId.Contains("skeleton")||monsterId.Contains("guardian")?11f:8f;
   var clock=ShadowLordWorldClock.Instance;if(clock!=null&&clock.IsNight&&(monsterId.Contains("wolf")||monsterId.Contains("skeleton")||monsterId.Contains("guardian")))range*=1.3f;
   return range;
  }
  float GetAttackRange(){if(boss)return 3.2f;if(monsterId.Contains("demon")||monsterId.Contains("abyss"))return 5.5f;return 2.2f;}
  float GetMoveSpeed(){
   float speed=boss ? (bossEnraged?1.05f:0.75f) : monsterId.Contains("wolf") ? 2.0f : monsterId.Contains("demon")||monsterId.Contains("abyss") ? 1.15f : monsterId.Contains("skeleton")||monsterId.Contains("guardian") ? 0.78f : 0.62f;
   var clock=ShadowLordWorldClock.Instance;if(clock!=null){if(clock.weather==ShadowLordWorldClock.Weather.Rain)speed*=.82f;if(clock.IsNight&&(monsterId.Contains("wolf")||monsterId.Contains("skeleton")||monsterId.Contains("guardian")))speed*=1.18f;}
   speed*=1f+Mathf.Min(.35f,Mathf.Max(0,level-1)*.006f);
   return speed;
  }
  float GetAttackCooldown(){if(boss)return bossEnraged?1.8f:2.5f;if(monsterId.Contains("wolf"))return 1.8f;if(monsterId.Contains("demon")||monsterId.Contains("abyss"))return 2.8f;if(monsterId.Contains("skeleton")||monsterId.Contains("guardian"))return 3.2f;return 3.6f;}
  int GetAttackDamage(){
   int damage=boss?(bossEnraged?27:18):monsterId.Contains("wolf")?5:monsterId.Contains("demon")||monsterId.Contains("abyss")?8:monsterId.Contains("skeleton")||monsterId.Contains("guardian")?10:6;
   damage+=Mathf.Max(0,(level-1)/5);
if(IsPackLeader())damage=Mathf.RoundToInt(damage*1.12f);
   if(ecologyRole=="alpha")damage=Mathf.RoundToInt(damage*1.25f);
   if(ecologyRole=="territory_guardian")damage=Mathf.RoundToInt(damage*1.55f);if(ecologyRole=="king")damage=Mathf.RoundToInt(damage*1.8f);if(ownerSpawner!=null&&ownerSpawner.HasKingAura(this))damage=Mathf.RoundToInt(damage*1.15f);if(ecologyRole=="boss_guard")damage=Mathf.RoundToInt(damage*1.2f);
   return damage;
  }
  string GetFaction(){
   if(monsterId.Contains("wolf"))return "beast";
   if(monsterId.Contains("skeleton")||monsterId.Contains("guardian"))return "undead";
   if(monsterId.Contains("demon")||monsterId.Contains("abyss")||monsterId.Contains("king"))return "demon";
   return "slime";
  }
  bool IsHostileTo(ShadowLordMonster other){return other!=null&&other!=this&&GetFaction()!=other.GetFaction();}
  ShadowLordMonster GetPackLeader(){
   ShadowLordMonster leader=this;float radius=12f;
   foreach(var other in activeMonsters){if(other==null||other==this||other.dying||other.monsterId!=monsterId)continue;float d=Vector3.Distance(transform.position,other.transform.position);if(d<=radius&&(other.level>leader.level||(other.level==leader.level&&other.GetInstanceID()<leader.GetInstanceID())))leader=other;}
   return leader;
  }
  bool IsPackLeader(){int members=0;foreach(var other in activeMonsters)if(other!=null&&!other.dying&&other.monsterId==monsterId&&Vector3.Distance(transform.position,other.transform.position)<=12f)members++;return members>1&&GetPackLeader()==this;}
  void FindMonsterRival(){
   bool hungry=hunger<58f;int intelligence=GetIntelligence();
   if(!IsPackLeader()){var leader=GetPackLeader();if(leader!=this&&leader.targetMonster!=null&&!leader.targetMonster.dying&&(hungry||IsHostileTo(leader.targetMonster))){targetMonster=leader.targetMonster;return;}}
   targetMonster=null;float best=hungry?18f:10f;float bestScore=float.MaxValue;
   foreach(var other in activeMonsters){
    if(other==null||other==this||other.dying||other.monsterId==monsterId)continue;
    bool hostile=IsHostileTo(other);if(!hostile&&!hungry)continue;
    if(!hostile&&other.level>level+Mathf.Max(2,intelligence/3))continue;
    float distance=Vector3.Distance(transform.position,other.transform.position);if(distance>best)continue;
    float score=distance-(intelligence>=5?(1f-(float)other.CurrentHp/Mathf.Max(1,other.maxHp))*Mathf.Min(5f,intelligence*.25f):0f);
    if(intelligence>=10&&other.level>level+3)score+=8f;
    if(score<bestScore){bestScore=score;targetMonster=other;}
   }
  }
  int GetIntelligence(){return level>=40?10:level>=25?8:level>=15?6:level>=10?4:level>=5?2:1;}
  void UpdateHunger(){
   hungerTick+=Time.deltaTime;if(hungerTick<1f)return;float elapsed=hungerTick;hungerTick=0f;
   float drain=monsterId.Contains("wolf")?1.15f:monsterId.Contains("demon")||monsterId.Contains("abyss")?1.3f:monsterId.Contains("skeleton")||monsterId.Contains("guardian")?.65f:.8f;
   hunger=Mathf.Max(0f,hunger-drain*elapsed);
   if(hunger<=8f){starvationTick+=elapsed;if(starvationTick>=8f){starvationTick=0f;hp-=Mathf.Max(1,maxHp/30);if(hp<=0){environmentalDeath=true;Debug.Log(displayName+" died from starvation.");Die();}}}else starvationTick=0f;
  }
  bool IsRestingBySchedule(){
   var clock=ShadowLordWorldClock.Instance;if(clock==null||boss)return false;
   bool night=clock.IsNight;
   if(monsterId.Contains("demon")||monsterId.Contains("abyss"))return !night;
   if(monsterId.Contains("skeleton")||monsterId.Contains("guardian"))return !night;
   if(monsterId.Contains("wolf"))return night==false&&clock.weather==ShadowLordWorldClock.Weather.Mist;
   return false;
  }
  void Update(){
   if(boss&&worldBoss)UpdateBossPhases();
   UpdateBreeding();
   UpdateHunger();
   if(isJuvenile){UpdateJuvenile();return;}
   if(poisonTicks>0){poisonTimer+=Time.deltaTime;if(poisonTimer>=1f){poisonTimer=0;poisonTicks--;hp-=poisonDamage;if(hp<=0){lastShadowAttacker=poisonAttacker;Die();return;}}}
   monsterScanTimer-=Time.deltaTime;
   if(monsterScanTimer<=0f){monsterScanTimer=Random.Range(1.5f,2.5f);FindMonsterRival();var threat=FindThreatNearYoung();if(threat!=null)targetMonster=threat;}
   if(target==null){var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
   float playerDistance=target?Vector3.Distance(transform.position,target.position):999f;
   float rivalDistance=targetMonster?Vector3.Distance(transform.position,targetMonster.transform.position):999f;
   bool resting=IsRestingBySchedule();
   float nestDistance=Vector3.Distance(transform.position,homePosition);
   bool underThreat=targetMonster!=null||playerDistance<GetAggroRange();
   if(!boss&&!resting&&hp<maxHp*.35f&&underThreat&&nestDistance>3f){Vector3 retreat=homePosition-transform.position;retreat.y=0;FaceDirection(retreat);transform.position=Vector3.MoveTowards(transform.position,homePosition,GetMoveSpeed()*1.2f*Time.deltaTime);return;}
   if(!boss&&nestDistance<=3f&&hp<maxHp&&(targetMonster==null||rivalDistance>8f)&&playerDistance>GetAggroRange()){nestHealTimer+=Time.deltaTime;if(nestHealTimer>=4f){nestHealTimer=0f;hp=Mathf.Min(maxHp,hp+Mathf.Max(1,maxHp/25));}}else nestHealTimer=0f;
   if(isRaiding&&!raidReached&&!resting){Vector3 raidDirection=raidTargetPosition-transform.position;raidDirection.y=0;if(raidDirection.magnitude>7f){FaceDirection(raidDirection);transform.position=Vector3.MoveTowards(transform.position,raidTargetPosition,GetMoveSpeed()*Time.deltaTime);return;}raidReached=true;FindMonsterRival();Debug.Log(displayName+" raid party reached enemy territory.");}
   if(targetMonster!=null&&!resting&&GetIntelligence()>=4&&hp<maxHp*.22f&&targetMonster.level>=level+3){Vector3 escape=transform.position-targetMonster.transform.position;escape.y=0;if(escape.sqrMagnitude<.01f)escape=transform.position-homePosition;FaceDirection(escape);transform.position=Vector3.MoveTowards(transform.position,transform.position+escape.normalized*8f,GetMoveSpeed()*Time.deltaTime);return;}
   if(targetMonster!=null&&!resting&&rivalDistance<(hunger<58f?18f:10f)&&(hunger<58f||rivalDistance<playerDistance*.85f)){
    Vector3 rivalDirection=targetMonster.transform.position-transform.position;rivalDirection.y=0;FaceDirection(rivalDirection);
    if(rivalDistance<=2.6f){
     attackTimer+=Time.deltaTime;
     if(attackTimer>=GetAttackCooldown()){attackTimer=0f;targetMonster.TakeDamageFromMonster(Mathf.Max(2,Mathf.RoundToInt(GetAttackDamage()*.65f)),this);}
    }else{
     attackTimer=0f;float rivalSpeed=GetMoveSpeed()*.8f;
     transform.position=Vector3.MoveTowards(transform.position,targetMonster.transform.position,rivalSpeed*Time.deltaTime);
    }
    return;
   }
   if(target!=null&&!resting){
    float d=playerDistance;
    if(d<GetAggroRange()){
     float attackRange=GetAttackRange();
     Vector3 direction=target.position-transform.position;direction.y=0;FaceDirection(direction);
     if(d<=attackRange){
      attackTimer+=Time.deltaTime;
      if(attackTimer>=GetAttackCooldown()){
       attackTimer=0f;var army=FindObjectOfType<ShadowArmyManager>();
       bool hitShadow=army&&army.DamageNearestShadow(transform.position,boss?30:GetAttackDamage());
       if(!hitShadow){var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.data.hp=Mathf.Max(0,gm.data.hp-Mathf.Max(1,GetAttackDamage()-gm.ArmorReduction));gm.Save();}}
      }
     }else{
      attackTimer=0f;float speed=GetMoveSpeed();
      if(monsterId.Contains("wolf")&&d>5f)speed*=1.45f;
      if(monsterId.Contains("demon")||monsterId.Contains("abyss")){if(d<4f)speed*=.35f;}
      transform.position=Vector3.MoveTowards(transform.position,target.position,speed*Time.deltaTime);
     }
     return;
    }
   }
   attackTimer=0f;
   if(resting){wanderPause=0f;return;}
   if(Vector3.Distance(transform.position,homePosition)>habitatLeash){
    Vector3 homeDirection=homePosition-transform.position;homeDirection.y=0;FaceDirection(homeDirection);
    transform.position=Vector3.MoveTowards(transform.position,homePosition,GetMoveSpeed()*Time.deltaTime);return;
   }
   if(wanderPause>0f){wanderPause-=Time.deltaTime;return;}
   wanderTimer-=Time.deltaTime;
   if(Vector3.Distance(transform.position,wanderTarget)<.8f||wanderTimer<=0f){wanderPause=Random.Range(.5f,1.8f);ChooseWanderTarget();return;}
   Vector3 roam=wanderTarget-transform.position;roam.y=0;FaceDirection(roam);
   transform.position=Vector3.MoveTowards(transform.position,wanderTarget,Mathf.Min(.8f,GetMoveSpeed()*.55f)*Time.deltaTime);
  }
  bool CanBreed(){return !boss&&!worldBoss&&!secretBoss&&!isJuvenile&&!dying&&breedingCooldown<=0f&&breedingTimer<=0f;}
  public void SetParents(ShadowLordMonster first,ShadowLordMonster second){isJuvenile=true;juvenileAge=120f;parentA=first;parentB=second;breedingTimer=999999f;}
  void UpdateJuvenile(){
   juvenileAge-=Time.deltaTime;
   if(juvenileAge<=0f||(parentA==null&&parentB==null)){isJuvenile=false;parentA=null;parentB=null;breedingTimer=Random.Range(45f,90f);Debug.Log(displayName+" has matured and can join the habitat.");return;}
   ShadowLordMonster guardian=parentA!=null&&!parentA.dying?parentA:parentB!=null&&!parentB.dying?parentB:null;
   ShadowLordMonster threat=null;float threatDistance=6.5f;
   foreach(var other in activeMonsters){if(other==null||other==this||other.dying||other.isJuvenile||!IsHostileTo(other))continue;float d=Vector3.Distance(transform.position,other.transform.position);if(d<threatDistance){threatDistance=d;threat=other;}}
   if(threat!=null){Vector3 away=transform.position-threat.transform.position;away.y=0;FaceDirection(away);transform.position=Vector3.MoveTowards(transform.position,transform.position+away.normalized*7f,GetMoveSpeed()*1.15f*Time.deltaTime);return;}
   if(guardian!=null){float d=Vector3.Distance(transform.position,guardian.transform.position);if(d>2.2f){Vector3 follow=guardian.transform.position-transform.position;follow.y=0;FaceDirection(follow);transform.position=Vector3.MoveTowards(transform.position,guardian.transform.position,GetMoveSpeed()*.8f*Time.deltaTime);}return;}
   if(Vector3.Distance(transform.position,homePosition)>5f)transform.position=Vector3.MoveTowards(transform.position,homePosition,GetMoveSpeed()*.5f*Time.deltaTime);
  }
  ShadowLordMonster FindThreatNearYoung(){
   if(isJuvenile)return null;ShadowLordMonster best=null;float bestDistance=9f;
   foreach(var young in activeMonsters){if(young==null||!young.isJuvenile||young.dying||(young.parentA!=this&&young.parentB!=this))continue;
    foreach(var other in activeMonsters){if(other==null||other==this||other==young||other.dying||!IsHostileTo(other))continue;float d=Vector3.Distance(young.transform.position,other.transform.position);if(d<bestDistance){bestDistance=d;best=other;}}
   }
   return best;
  }
  void UpdateBreeding(){
   if(boss||worldBoss||secretBoss||dying)return;
   if(breedingCooldown>0f)breedingCooldown-=Time.deltaTime;
   if(breedingTimer>0f){breedingTimer-=Time.deltaTime;return;}
   if(ownerSpawner==null)return;
   foreach(var mate in activeMonsters){
    if(mate==null||mate==this||mate.monsterId!=monsterId||!mate.CanBreed())continue;
    if(Vector3.Distance(transform.position,mate.transform.position)>6f)continue;
    if(ownerSpawner.TryBreed(this,mate))return;
   }
   breedingTimer=Random.Range(12f,22f);
  }
  public void SetBreedingCooldown(){breedingCooldown=90f;breedingTimer=Random.Range(55f,95f);}
  public void InheritStrength(int inheritedLevel){
   int gained=Mathf.Max(0,inheritedLevel-level);if(gained<=0)return;
   level+=gained;float scale=1f+gained*.12f;maxHp=Mathf.RoundToInt(maxHp*scale);hp=maxHp;
   xpReward=Mathf.RoundToInt(xpReward*(1f+gained*.10f));coinReward=Mathf.RoundToInt(coinReward*(1f+gained*.08f));
   transform.localScale*=1f+Mathf.Min(.25f,gained*.012f);
   Debug.Log(displayName+" inherited bloodline strength: Lv."+level);
  }
  void GainHuntExperience(ShadowLordMonster prey){
   monsterKills++;huntXp+=Mathf.Max(10,prey.level*12);
   int needed=60+level*30;
   while(huntXp>=needed){huntXp-=needed;level++;maxHp+=Mathf.Max(8,level*3);hp=Mathf.Min(maxHp,hp+maxHp/3);xpReward+=Mathf.Max(5,level*2);coinReward+=Mathf.Max(2,level);needed=60+level*30;transform.localScale*=1.025f;if(level>=25&&ecologyRole=="alpha")ApplyEcologyRole("territory_guardian");else if(level>=10&&string.IsNullOrEmpty(ecologyRole))ApplyEcologyRole("alpha");if(level==5||level==10||level==15||level==25||level==40)Debug.Log(displayName+" intelligence evolved to tier "+GetIntelligence()+" at Lv."+level);Debug.Log(displayName+" leveled up from hunting! Lv."+level+" | kills="+monsterKills);}
  }
  void UpdateBossPhases(){
   float healthRatio=maxHp>0?(float)hp/maxHp:0f;
   if(!bossEnraged&&healthRatio<=.5f){
    bossEnraged=true;bossSpecialTimer=Mathf.Min(bossSpecialTimer,3f);
    foreach(var renderer in GetComponentsInChildren<Renderer>()){var material=renderer.material;if(material.HasProperty("_EmissionColor")){material.EnableKeyword("_EMISSION");material.SetColor("_EmissionColor",new Color(.9f,.04f,.025f)*2.2f);}}
    Debug.Log(displayName+" enters ENRAGE phase!");
   }
   if(!bossSummoned&&healthRatio<=.3f){bossSummoned=true;if(ownerSpawner!=null)ownerSpawner.SummonBossReinforcements(transform.position,2);Debug.Log(displayName+" calls reinforcements!");}
   if(bossWarningTimer>0f){
    bossWarningTimer-=Time.deltaTime;
    if(bossWarningTimer<=0f){
     if(bossWarning!=null)Destroy(bossWarning);bossWarning=null;
     bool hit=false;
     if(bossAttackKind=="wolf_pounce"&&target!=null){
      Vector3 dash=target.position-transform.position;dash.y=0;transform.position+=dash.normalized*3.5f;hit=Vector3.Distance(target.position,transform.position)<=3.4f;
     }else if(target!=null){hit=Vector3.Distance(target.position,bossWarningPosition)<=bossAttackRadius;}
     if(hit){var army=FindObjectOfType<ShadowArmyManager>();bool hitShadow=army&&army.DamageNearestShadow(bossWarningPosition,bossAttackDamage);if(!hitShadow&&target!=null&&Vector3.Distance(target.position,bossWarningPosition)<=bossAttackRadius){var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.data.hp=Mathf.Max(0,gm.data.hp-Mathf.Max(1,bossAttackDamage-gm.ArmorReduction));gm.Save();}}}
     Debug.Log(displayName+" uses "+bossAttackKind+"!");
    }
    return;
   }
   bossSpecialTimer-=Time.deltaTime;
   if(bossSpecialTimer<=0f&&target!=null&&Vector3.Distance(transform.position,target.position)<=12f){
    bossSpecialTimer=bossEnraged?7f:11f;bossWarningPosition=target.position;bossAttackKind="territory_slam";bossAttackRadius=5.5f;bossAttackDamage=bossEnraged?54:36;
    if(monsterId.Contains("wolf")){bossAttackKind="wolf_pounce";bossAttackRadius=3.4f;bossAttackDamage=bossEnraged?66:44;}
    else if(monsterId.Contains("skeleton")||monsterId.Contains("guardian")){bossAttackKind="bone_wave";bossAttackRadius=4.2f;bossAttackDamage=bossEnraged?60:40;}
    else if(monsterId.Contains("demon")||monsterId.Contains("abyss")||monsterId.Contains("king")){bossAttackKind="abyss_fireburst";bossAttackRadius=7f;bossAttackDamage=bossEnraged?72:48;}
    bossWarning=GameObject.CreatePrimitive(PrimitiveType.Cylinder);bossWarning.name="Boss "+bossAttackKind+" Warning";bossWarning.transform.position=bossWarningPosition+Vector3.up*.08f;
    bossWarning.transform.localScale=bossAttackKind=="wolf_pounce"?new Vector3(2.8f,.08f,9f):new Vector3(bossAttackRadius*2f,.08f,bossAttackRadius*2f);
    if(bossAttackKind=="wolf_pounce"){Vector3 direction=bossWarningPosition-transform.position;direction.y=0;if(direction.sqrMagnitude>.01f)bossWarning.transform.rotation=Quaternion.LookRotation(direction);}
    var renderer=bossWarning.GetComponent<Renderer>();var warningMat=new Material(Shader.Find("Standard"));
    Color warningColor=bossAttackKind=="wolf_pounce"?new Color(1f,.65f,.05f):bossAttackKind=="bone_wave"?new Color(.75f,.9f,1f):bossAttackKind=="abyss_fireburst"?new Color(1f,.12f,.015f):new Color(.8f,.08f,.7f);
    warningMat.color=warningColor;warningMat.EnableKeyword("_EMISSION");warningMat.SetColor("_EmissionColor",warningColor*2f);renderer.sharedMaterial=warningMat;Destroy(bossWarning.GetComponent<Collider>());bossWarningTimer=bossAttackKind=="wolf_pounce"?.65f:bossAttackKind=="bone_wave"?.85f:1f;
   }
  }
  public void ApplyEcologyRole(string role){
   if(string.IsNullOrEmpty(role)||ecologyRole==role||ecologyRole=="king"||ecologyRole=="boss_guard"||(ecologyRole=="territory_guardian"&&role!="king")||(ecologyRole=="alpha"&&role!="territory_guardian"&&role!="king"))return;
   ecologyRole=role;
   float hpScale=role=="king"?3.8f:role=="territory_guardian"?2.4f:role=="boss_guard"?1.35f:1.65f;
   float damageScale=role=="territory_guardian"?1.55f:role=="boss_guard"?1.2f:1.25f;
   maxHp=Mathf.RoundToInt(maxHp*hpScale);hp=maxHp;
   xpReward=Mathf.RoundToInt(xpReward*(role=="king"?4.5f:role=="territory_guardian"?2.8f:role=="boss_guard"?1.25f:1.8f));
   coinReward=Mathf.RoundToInt(coinReward*(role=="king"?4f:role=="territory_guardian"?2.5f:role=="boss_guard"?1.2f:1.7f));
   level+=role=="king"?15:role=="territory_guardian"?8:role=="boss_guard"?2:4;
   displayName=(role=="king"?"Monster King ":role=="territory_guardian"?"Territory Guardian ":role=="boss_guard"?"Boss Guard ":"Alpha ")+displayName;
   transform.localScale*=role=="king"?1.65f:role=="territory_guardian"?1.38f:role=="boss_guard"?1.12f:1.2f;
   foreach(var renderer in GetComponentsInChildren<Renderer>()){
    var material=new Material(renderer.sharedMaterial);
    Color aura=role=="king"?new Color(.95f,.72f,.12f):role=="territory_guardian"?new Color(.72f,.12f,.9f):role=="boss_guard"?new Color(.8f,.12f,.18f):new Color(1f,.62f,.12f);
    material.color=Color.Lerp(material.color,aura,.32f);
    if(material.HasProperty("_EmissionColor")){material.EnableKeyword("_EMISSION");material.SetColor("_EmissionColor",aura*1.8f);}
    renderer.material=material;
   }
   var crown=GameObject.CreatePrimitive(PrimitiveType.Cylinder);crown.name="Ecology "+role+" Crown";crown.transform.SetParent(transform,false);crown.transform.localPosition=Vector3.up*(role=="king"?3.05f:role=="territory_guardian"?2.3f:role=="boss_guard"?1.9f:1.8f);crown.transform.localScale=role=="king"?new Vector3(1.05f,.22f,1.05f):new Vector3(.75f,.12f,.75f);
   var crownRenderer=crown.GetComponent<Renderer>();var crownMat=new Material(Shader.Find("Standard"));crownMat.color=role=="king"?new Color(1f,.72f,.08f):role=="territory_guardian"?new Color(.62f,.08f,.9f):role=="boss_guard"?new Color(.8f,.08f,.12f):new Color(1f,.58f,.08f);crownMat.EnableKeyword("_EMISSION");crownMat.SetColor("_EmissionColor",crownMat.color*2f);crownRenderer.sharedMaterial=crownMat;Destroy(crown.GetComponent<Collider>());
   Debug.Log("ECOLOGY RANK EVOLVED: "+displayName+" | "+ecologyRole);
  }
  public void ApplyRareVariant(string variant){if(string.IsNullOrEmpty(variant)||variantId==variant)return;variantId=variant;float hpScale=1.5f,rewardScale=1.5f,visualScale=1.12f;Color aura=new Color(.25f,.75f,1f);if(variant=="ancient"){hpScale=2.5f;rewardScale=2.2f;visualScale=1.28f;aura=new Color(1f,.48f,.08f);}else if(variant=="prismatic"){hpScale=4f;rewardScale=4f;visualScale=1.48f;aura=new Color(.95f,.25f,.85f);}else variant="elite";level+=variant=="elite"?3:variant=="ancient"?8:15;maxHp=Mathf.RoundToInt(maxHp*hpScale);hp=maxHp;xpReward=Mathf.RoundToInt(xpReward*rewardScale);coinReward=Mathf.RoundToInt(coinReward*rewardScale);transform.localScale*=visualScale;displayName=(variant=="elite"?"Elite ":variant=="ancient"?"Ancient ":"Prismatic ")+displayName;foreach(var renderer in GetComponentsInChildren<Renderer>()){var material=new Material(renderer.sharedMaterial);material.color=Color.Lerp(material.color,aura,.38f);if(material.HasProperty("_EmissionColor")){material.EnableKeyword("_EMISSION");material.SetColor("_EmissionColor",aura*1.4f);}renderer.material=material;}Debug.Log("RARE MONSTER SPAWNED: "+displayName+" | Lv."+level);}
  public void SetWorldBoss(int tier){worldBoss=true;worldBossTier=Mathf.Clamp(tier,1,5);boss=true;int multiplier=2+worldBossTier;level+=worldBossTier*5;maxHp*=multiplier;xpReward*=multiplier;coinReward*=multiplier;transform.localScale*=1.25f+worldBossTier*.08f;displayName="World "+displayName;
  }
  public void MakeSecretBoss(){secretBoss=true;boss=true;worldBoss=true;worldBossTier=5;displayName="Abyssal Sovereign";maxHp=Mathf.RoundToInt(maxHp*2.5f);xpReward*=3;coinReward*=3;transform.localScale*=1.35f;}
  public void SetCurrentHealth(int health){maxHp=Mathf.Max(1,health);hp=maxHp;}
  public void ApplyPoison(ShadowArmyManager.Shadow attacker,int damagePerTick,int ticks){poisonAttacker=attacker;poisonDamage=Mathf.Max(1,damagePerTick);poisonTicks=Mathf.Max(poisonTicks,ticks);poisonTimer=0f;}
  public void TakeDamage(int damage){TakeDamage(damage,null);}
  public void TakeDamage(int damage,ShadowArmyManager.Shadow attacker){playerContributed=true;if(attacker!=null)lastShadowAttacker=attacker;hp-=Mathf.Max(1,damage);if(hp<=0)Die();}
  public void TakeDamageFromMonster(int damage){TakeDamageFromMonster(damage,null);}
  public void TakeDamageFromMonster(int damage,ShadowLordMonster attacker){monsterKill=true;hp-=Mathf.Max(1,damage);if(hp<=0){if(attacker!=null){attacker.FeedAfterHunt(Mathf.Max(1,attacker.maxHp/5));attacker.GainHuntExperience(this);attacker.RegisterRaidKill(this);}Die();}}
  void FeedAfterHunt(int amount){if(dying)return;hp=Mathf.Min(maxHp,hp+amount);hunger=Mathf.Min(100f,hunger+55f);Debug.Log(displayName+" fed after a successful hunt. Hunger="+Mathf.RoundToInt(hunger));}
  void Die(){if(dying)return;dying=true;if(bossWarning!=null)Destroy(bossWarning);if(!environmentalDeath&&(!monsterKill||playerContributed)){var army=FindObjectOfType<ShadowArmyManager>();if(army&&lastShadowAttacker!=null)army.AwardShadowXp(lastShadowAttacker,xpReward);var gm=ShadowLordGameManager.Instance;if(gm){gm.AddXp(xpReward);gm.AddCoins(coinReward);gm.AddItem(dropId,dropAmount);if(secretBoss){gm.AddItem("abyss_sigil",3);Debug.Log("Abyssal Sovereign dropped 3 Abyss Sigils!");}else if(worldBoss){gm.AddItem("abyss_sigil",Mathf.Clamp(1+worldBossTier/3,1,2));string mythic=monsterId.Contains("wolf")?"voidfang_staff":monsterId.Contains("skeleton")||monsterId.Contains("guardian")?"bone_sovereign_armor":"infernal_crown";gm.AddItem(mythic,1);Debug.Log("WORLD BOSS MYTHIC DROP: "+mythic);}else if(boss&&Random.value<0.35f){gm.AddItem("abyss_sigil",1);}
    if(worldBoss||secretBoss||variantId=="elite"||variantId=="ancient"||variantId=="prismatic"||Random.value<(boss ? 0.45f : 0.035f)){string gear=level>=40?(Random.value<.5f?"abyss_staff":"abyss_armor"):level>=15?(Random.value<.5f?"shadow_staff":"bone_armor"):(Random.value<.5f?"shadow_staff":"bone_armor");gm.AddItem(gear,1);Debug.Log("Equipment loot: "+gear);}
    if(worldBoss||secretBoss||variantId=="prismatic"||boss&&Random.value<.20f)gm.AddItem(level>=40?"abyss_amulet":"soul_ring",1);if(Random.value<.08f)gm.AddItem("healing_herb",1);if(variantId=="ancient"&&Random.value<.35f)gm.AddItem("abyss_sigil",1);if(variantId=="prismatic")gm.AddItem("abyss_sigil",2);if(army&&gm.data.necromancerAwakened)army.RaiseFromDefeatedMonster(this);}var invasion=FindObjectOfType<ShadowLordInvasionManager>();if(invasion)invasion.OnMonsterKilled(monsterId);var guild=FindObjectOfType<ShadowLordGuildManager>();if(guild)guild.OnMonsterKilled(monsterId);}else{Debug.Log(displayName+" was defeated by another monster. No player loot or XP awarded.");}Destroy(gameObject);}
 }
}