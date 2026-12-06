using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordMonster:MonoBehaviour {
  static readonly List<ShadowLordMonster> activeMonsters=new List<ShadowLordMonster>();
  void OnEnable(){if(!activeMonsters.Contains(this))activeMonsters.Add(this);}
  void OnDisable(){activeMonsters.Remove(this);}
  public string monsterId="slime"; public string displayName="Forest Slime"; public int level=1,maxHp=50,xpReward=25,coinReward=8; public string dropId="slime_gel"; public int dropAmount=1; public bool boss=false; public bool secretBoss=false; public bool worldBoss=false; public int worldBossTier=0; public string variantId=""; public string ecologyRole=""; public int CurrentHp=>hp; public bool CanBeExtracted=>!boss||hp<=Mathf.CeilToInt(maxHp*.25f);
  int hp; bool dying; bool monsterKill; bool playerContributed; float attackTimer; Transform target; ShadowLordMonster targetMonster; float monsterScanTimer; ShadowArmyManager.Shadow lastShadowAttacker; float poisonTimer; float habitatLeash=24f; int poisonTicks; int poisonDamage; ShadowArmyManager.Shadow poisonAttacker; Vector3 homePosition; Vector3 wanderTarget; float wanderTimer; float wanderPause; ShadowLordMonsterSpawner ownerSpawner; bool bossEnraged; bool bossSummoned; float bossSpecialTimer=8f; float bossWarningTimer; Vector3 bossWarningPosition; GameObject bossWarning;
  public void Configure(string id,string title,int lv,int health,int xp,int coins,string drop,bool isBoss=false){monsterId=id;displayName=title;level=lv;maxHp=health;hp=health;xpReward=xp;coinReward=coins;dropId=drop;boss=isBoss;}
  void Start(){hp=maxHp;homePosition=transform.position;if(boss)habitatLeash=48f;ChooseWanderTarget();var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
  public void SetSpawner(ShadowLordMonsterSpawner spawner){ownerSpawner=spawner;}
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
   return speed;
  }
  float GetAttackCooldown(){if(boss)return bossEnraged?1.8f:2.5f;if(monsterId.Contains("wolf"))return 1.8f;if(monsterId.Contains("demon")||monsterId.Contains("abyss"))return 2.8f;if(monsterId.Contains("skeleton")||monsterId.Contains("guardian"))return 3.2f;return 3.6f;}
  int GetAttackDamage(){
   int damage=boss?(bossEnraged?27:18):monsterId.Contains("wolf")?5:monsterId.Contains("demon")||monsterId.Contains("abyss")?8:monsterId.Contains("skeleton")||monsterId.Contains("guardian")?10:6;
   if(ecologyRole=="alpha")damage=Mathf.RoundToInt(damage*1.25f);
   if(ecologyRole=="territory_guardian")damage=Mathf.RoundToInt(damage*1.55f);if(ecologyRole=="boss_guard")damage=Mathf.RoundToInt(damage*1.2f);
   return damage;
  }
  string GetFaction(){
   if(monsterId.Contains("wolf"))return "beast";
   if(monsterId.Contains("skeleton")||monsterId.Contains("guardian"))return "undead";
   if(monsterId.Contains("demon")||monsterId.Contains("abyss")||monsterId.Contains("king"))return "demon";
   return "slime";
  }
  bool IsHostileTo(ShadowLordMonster other){return other!=null&&other!=this&&GetFaction()!=other.GetFaction();}
  void FindMonsterRival(){
   targetMonster=null;float best=10f;
   foreach(var other in activeMonsters){
    if(!IsHostileTo(other)||other.dying)continue;
    float d=(other.transform.position-transform.position).sqrMagnitude;
    if(d<best*best){best=Mathf.Sqrt(d);targetMonster=other;}
   }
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
   if(poisonTicks>0){poisonTimer+=Time.deltaTime;if(poisonTimer>=1f){poisonTimer=0;poisonTicks--;hp-=poisonDamage;if(hp<=0){lastShadowAttacker=poisonAttacker;Die();return;}}}
   monsterScanTimer-=Time.deltaTime;
   if(monsterScanTimer<=0f){monsterScanTimer=Random.Range(1.5f,2.5f);FindMonsterRival();}
   if(target==null){var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
   float playerDistance=target?Vector3.Distance(transform.position,target.position):999f;
   float rivalDistance=targetMonster?Vector3.Distance(transform.position,targetMonster.transform.position):999f;
   bool resting=IsRestingBySchedule();
   if(targetMonster!=null&&!resting&&rivalDistance<10f&&rivalDistance<playerDistance*.85f){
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
     var army=FindObjectOfType<ShadowArmyManager>();bool hitShadow=army&&army.DamageNearestShadow(bossWarningPosition,32);
     if(!hitShadow&&target!=null&&Vector3.Distance(target.position,bossWarningPosition)<=5.5f){var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.data.hp=Mathf.Max(0,gm.data.hp-Mathf.Max(1,GetAttackDamage()*2-gm.ArmorReduction));gm.Save();}}
     Debug.Log(displayName+" unleashes a territory slam!");
    }
    return;
   }
   bossSpecialTimer-=Time.deltaTime;
   if(bossSpecialTimer<=0f&&target!=null&&Vector3.Distance(transform.position,target.position)<=9f){
    bossSpecialTimer=bossEnraged?7f:11f;bossWarningPosition=target.position;
    bossWarning=GameObject.CreatePrimitive(PrimitiveType.Cylinder);bossWarning.name="Boss Slam Warning";bossWarning.transform.position=bossWarningPosition+Vector3.up*.08f;bossWarning.transform.localScale=new Vector3(11f,.08f,11f);
    var renderer=bossWarning.GetComponent<Renderer>();var warningMat=new Material(Shader.Find("Standard"));warningMat.color=new Color(1f,.12f,.025f);warningMat.EnableKeyword("_EMISSION");warningMat.SetColor("_EmissionColor",new Color(1f,.04f,.01f)*2f);renderer.sharedMaterial=warningMat;Destroy(bossWarning.GetComponent<Collider>());bossWarningTimer=.9f;
   }
  }
  public void ApplyEcologyRole(string role){
   if(string.IsNullOrEmpty(role)||!string.IsNullOrEmpty(ecologyRole))return;
   ecologyRole=role;
   float hpScale=role=="territory_guardian"?2.4f:role=="boss_guard"?1.35f:1.65f;
   float damageScale=role=="territory_guardian"?1.55f:role=="boss_guard"?1.2f:1.25f;
   maxHp=Mathf.RoundToInt(maxHp*hpScale);hp=maxHp;
   xpReward=Mathf.RoundToInt(xpReward*(role=="territory_guardian"?2.8f:role=="boss_guard"?1.25f:1.8f));
   coinReward=Mathf.RoundToInt(coinReward*(role=="territory_guardian"?2.5f:role=="boss_guard"?1.2f:1.7f));
   level+=role=="territory_guardian"?8:role=="boss_guard"?2:4;
   displayName=(role=="territory_guardian"?"Territory Guardian ":role=="boss_guard"?"Boss Guard ":"Alpha ")+displayName;
   transform.localScale*=role=="territory_guardian"?1.38f:role=="boss_guard"?1.12f:1.2f;
   foreach(var renderer in GetComponentsInChildren<Renderer>()){
    var material=new Material(renderer.sharedMaterial);
    Color aura=role=="territory_guardian"?new Color(.72f,.12f,.9f):role=="boss_guard"?new Color(.8f,.12f,.18f):new Color(1f,.62f,.12f);
    material.color=Color.Lerp(material.color,aura,.32f);
    if(material.HasProperty("_EmissionColor")){material.EnableKeyword("_EMISSION");material.SetColor("_EmissionColor",aura*1.8f);}
    renderer.material=material;
   }
   var crown=GameObject.CreatePrimitive(PrimitiveType.Cylinder);crown.name="Ecology "+role+" Crown";crown.transform.SetParent(transform,false);crown.transform.localPosition=Vector3.up*(role=="territory_guardian"?2.3f:role=="boss_guard"?1.9f:1.8f);crown.transform.localScale=new Vector3(.75f,.12f,.75f);
   var crownRenderer=crown.GetComponent<Renderer>();var crownMat=new Material(Shader.Find("Standard"));crownMat.color=role=="territory_guardian"?new Color(.62f,.08f,.9f):role=="boss_guard"?new Color(.8f,.08f,.12f):new Color(1f,.58f,.08f);crownMat.EnableKeyword("_EMISSION");crownMat.SetColor("_EmissionColor",crownMat.color*2f);crownRenderer.sharedMaterial=crownMat;Destroy(crown.GetComponent<Collider>());
   Debug.Log("ECOLOGY ELITE: "+displayName+" | "+ecologyRole);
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
  public void TakeDamageFromMonster(int damage,ShadowLordMonster attacker){monsterKill=true;hp-=Mathf.Max(1,damage);if(hp<=0){if(attacker!=null)attacker.FeedAfterHunt(Mathf.Max(1,attacker.maxHp/5));Die();}}
  void FeedAfterHunt(int amount){if(dying)return;hp=Mathf.Min(maxHp,hp+amount);}
  void Die(){if(dying)return;dying=true;if(bossWarning!=null)Destroy(bossWarning);if(!monsterKill||playerContributed){var army=FindObjectOfType<ShadowArmyManager>();if(army&&lastShadowAttacker!=null)army.AwardShadowXp(lastShadowAttacker,xpReward);var gm=ShadowLordGameManager.Instance;if(gm){gm.AddXp(xpReward);gm.AddCoins(coinReward);gm.AddItem(dropId,dropAmount);if(secretBoss){gm.AddItem("abyss_sigil",3);Debug.Log("Abyssal Sovereign dropped 3 Abyss Sigils!");}else if(worldBoss){gm.AddItem("abyss_sigil",Mathf.Clamp(1+worldBossTier/3,1,2));Debug.Log("WORLD BOSS REWARD: Abyss Sigils");}else if(boss&&Random.value<0.35f){gm.AddItem("abyss_sigil",1);}
    if(worldBoss||secretBoss||variantId=="elite"||variantId=="ancient"||variantId=="prismatic"||Random.value<(boss ? 0.45f : 0.035f)){string gear=level>=40?(Random.value<.5f?"abyss_staff":"abyss_armor"):level>=15?(Random.value<.5f?"shadow_staff":"bone_armor"):(Random.value<.5f?"shadow_staff":"bone_armor");gm.AddItem(gear,1);Debug.Log("Equipment loot: "+gear);}
    if(worldBoss||secretBoss||variantId=="prismatic"||boss&&Random.value<.20f)gm.AddItem(level>=40?"abyss_amulet":"soul_ring",1);if(Random.value<.08f)gm.AddItem("healing_herb",1);if(variantId=="ancient"&&Random.value<.35f)gm.AddItem("abyss_sigil",1);if(variantId=="prismatic")gm.AddItem("abyss_sigil",2);if(army&&gm.data.necromancerAwakened)army.RaiseFromDefeatedMonster(this);}var invasion=FindObjectOfType<ShadowLordInvasionManager>();if(invasion)invasion.OnMonsterKilled(monsterId);var guild=FindObjectOfType<ShadowLordGuildManager>();if(guild)guild.OnMonsterKilled(monsterId);}else{Debug.Log(displayName+" was defeated by another monster. No player loot or XP awarded.");}Destroy(gameObject);}
 }
}