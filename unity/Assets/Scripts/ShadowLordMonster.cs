using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordMonster:MonoBehaviour {
  public string monsterId="slime"; public string displayName="Forest Slime"; public int level=1,maxHp=50,xpReward=25,coinReward=8; public string dropId="slime_gel"; public int dropAmount=1; public bool boss=false; public bool secretBoss=false; public bool worldBoss=false; public int worldBossTier=0; public string variantId=""; public int CurrentHp=>hp; public bool CanBeExtracted=>!boss||hp<=Mathf.CeilToInt(maxHp*.25f);
  int hp; bool dying; float attackTimer; Transform target; ShadowArmyManager.Shadow lastShadowAttacker; float poisonTimer; int poisonTicks; int poisonDamage; ShadowArmyManager.Shadow poisonAttacker; Vector3 homePosition; Vector3 wanderTarget; float wanderTimer; float wanderPause;
  public void Configure(string id,string title,int lv,int health,int xp,int coins,string drop,bool isBoss=false){monsterId=id;displayName=title;level=lv;maxHp=health;hp=health;xpReward=xp;coinReward=coins;dropId=drop;boss=isBoss;}
  void Start(){hp=maxHp;homePosition=transform.position;ChooseWanderTarget();var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
  void ChooseWanderTarget(){Vector2 offset=Random.insideUnitCircle*9f;wanderTarget=homePosition+new Vector3(offset.x,0,offset.y);wanderTimer=Random.Range(3f,6f);}
  void FaceDirection(Vector3 direction){direction.y=0;if(direction.sqrMagnitude>.01f)transform.rotation=Quaternion.Slerp(transform.rotation,Quaternion.LookRotation(direction),Time.deltaTime*5f);}
  void Update(){
   if(poisonTicks>0){poisonTimer+=Time.deltaTime;if(poisonTimer>=1f){poisonTimer=0;poisonTicks--;hp-=poisonDamage;if(hp<=0){lastShadowAttacker=poisonAttacker;Die();return;}}}
   if(target==null){var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
   if(target!=null){float d=Vector3.Distance(transform.position,target.position);
    if(d<2.2f){attackTimer+=Time.deltaTime;FaceDirection(target.position-transform.position);if(attackTimer>2.5f){attackTimer=0;var army=FindObjectOfType<ShadowArmyManager>();bool hitShadow=army&&army.DamageNearestShadow(transform.position,boss?30:12);if(!hitShadow){var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.data.hp=Mathf.Max(0,gm.data.hp-Mathf.Max(1,(boss?18:5)-gm.ArmorReduction));gm.Save();}}}return;}
    if(d<12f){attackTimer=0;Vector3 destination=target.position;destination.y=transform.position.y;FaceDirection(destination-transform.position);transform.position=Vector3.MoveTowards(transform.position,destination,1.1f*Time.deltaTime);return;}
   }
   attackTimer=0;
   if(wanderPause>0f){wanderPause-=Time.deltaTime;return;}
   wanderTimer-=Time.deltaTime;
   if(Vector3.Distance(transform.position,wanderTarget)<.8f||wanderTimer<=0f){wanderPause=Random.Range(.5f,1.8f);ChooseWanderTarget();return;}
   Vector3 roam=wanderTarget-transform.position;roam.y=0;FaceDirection(roam);transform.position=Vector3.MoveTowards(transform.position,wanderTarget,(boss?0.75f:0.9f)*Time.deltaTime);
  }
  public void ApplyRareVariant(string variant){if(string.IsNullOrEmpty(variant)||variantId==variant)return;variantId=variant;float hpScale=1.5f,rewardScale=1.5f,visualScale=1.12f;Color aura=new Color(.25f,.75f,1f);if(variant=="ancient"){hpScale=2.5f;rewardScale=2.2f;visualScale=1.28f;aura=new Color(1f,.48f,.08f);}else if(variant=="prismatic"){hpScale=4f;rewardScale=4f;visualScale=1.48f;aura=new Color(.95f,.25f,.85f);}else variant="elite";level+=variant=="elite"?3:variant=="ancient"?8:15;maxHp=Mathf.RoundToInt(maxHp*hpScale);hp=maxHp;xpReward=Mathf.RoundToInt(xpReward*rewardScale);coinReward=Mathf.RoundToInt(coinReward*rewardScale);transform.localScale*=visualScale;displayName=(variant=="elite"?"Elite ":variant=="ancient"?"Ancient ":"Prismatic ")+displayName;foreach(var renderer in GetComponentsInChildren<Renderer>()){var material=new Material(renderer.sharedMaterial);material.color=Color.Lerp(material.color,aura,.38f);if(material.HasProperty("_EmissionColor")){material.EnableKeyword("_EMISSION");material.SetColor("_EmissionColor",aura*1.4f);}renderer.material=material;}Debug.Log("RARE MONSTER SPAWNED: "+displayName+" | Lv."+level);}
  public void SetWorldBoss(int tier){worldBoss=true;worldBossTier=Mathf.Clamp(tier,1,5);boss=true;int multiplier=2+worldBossTier;level+=worldBossTier*5;maxHp*=multiplier;xpReward*=multiplier;coinReward*=multiplier;transform.localScale*=1.25f+worldBossTier*.08f;displayName="World "+displayName;
  }
  public void MakeSecretBoss(){secretBoss=true;boss=true;worldBoss=true;worldBossTier=5;displayName="Abyssal Sovereign";maxHp=Mathf.RoundToInt(maxHp*2.5f);xpReward*=3;coinReward*=3;transform.localScale*=1.35f;}
  public void SetCurrentHealth(int health){maxHp=Mathf.Max(1,health);hp=maxHp;}
  public void ApplyPoison(ShadowArmyManager.Shadow attacker,int damagePerTick,int ticks){poisonAttacker=attacker;poisonDamage=Mathf.Max(1,damagePerTick);poisonTicks=Mathf.Max(poisonTicks,ticks);poisonTimer=0f;}
  public void TakeDamage(int damage){TakeDamage(damage,null);}
  public void TakeDamage(int damage,ShadowArmyManager.Shadow attacker){if(attacker!=null)lastShadowAttacker=attacker;hp-=Mathf.Max(1,damage);if(hp<=0)Die();}
  void Die(){if(dying)return;dying=true;var army=FindObjectOfType<ShadowArmyManager>();if(army&&lastShadowAttacker!=null)army.AwardShadowXp(lastShadowAttacker,xpReward);var gm=ShadowLordGameManager.Instance;if(gm){gm.AddXp(xpReward);gm.AddCoins(coinReward);gm.AddItem(dropId,dropAmount);if(secretBoss){gm.AddItem("abyss_sigil",3);Debug.Log("Abyssal Sovereign dropped 3 Abyss Sigils!");}else if(worldBoss){gm.AddItem("abyss_sigil",Mathf.Clamp(1+worldBossTier/3,1,2));Debug.Log("WORLD BOSS REWARD: Abyss Sigils");}else if(boss&&Random.value<0.35f){gm.AddItem("abyss_sigil",1);}
    if(worldBoss||secretBoss||variantId=="elite"||variantId=="ancient"||variantId=="prismatic"||Random.value<(boss ? 0.45f : 0.035f)){string gear=level>=40?(Random.value<.5f?"abyss_staff":"abyss_armor"):level>=15?(Random.value<.5f?"shadow_staff":"bone_armor"):(Random.value<.5f?"shadow_staff":"bone_armor");gm.AddItem(gear,1);Debug.Log("Equipment loot: "+gear);}
    if(worldBoss||secretBoss||variantId=="prismatic"||boss&&Random.value<.20f)gm.AddItem(level>=40?"abyss_amulet":"soul_ring",1);if(Random.value<.08f)gm.AddItem("healing_herb",1);if(variantId=="ancient"&&Random.value<.35f)gm.AddItem("abyss_sigil",1);if(variantId=="prismatic")gm.AddItem("abyss_sigil",2);if(army&&gm.data.necromancerAwakened)army.RaiseFromDefeatedMonster(this);}var invasion=FindObjectOfType<ShadowLordInvasionManager>();if(invasion)invasion.OnMonsterKilled(monsterId);var guild=FindObjectOfType<ShadowLordGuildManager>();if(guild)guild.OnMonsterKilled(monsterId);Destroy(gameObject);}
 }
}