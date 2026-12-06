using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordMonster:MonoBehaviour {
  public string monsterId="slime"; public string displayName="Forest Slime"; public int level=1,maxHp=50,xpReward=25,coinReward=8; public string dropId="slime_gel"; public int dropAmount=1; public bool boss=false; public bool secretBoss=false; public int CurrentHp=>hp; public bool CanBeExtracted=>!boss||hp<=Mathf.CeilToInt(maxHp*.25f);
  int hp; float attackTimer; Transform target; ShadowArmyManager.Shadow lastShadowAttacker; float poisonTimer; int poisonTicks; int poisonDamage; ShadowArmyManager.Shadow poisonAttacker;
  public void Configure(string id,string title,int lv,int health,int xp,int coins,string drop,bool isBoss=false){monsterId=id;displayName=title;level=lv;maxHp=health;hp=health;xpReward=xp;coinReward=coins;dropId=drop;boss=isBoss;}
  void Start(){hp=maxHp;var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
  void Update(){if(poisonTicks>0){poisonTimer+=Time.deltaTime;if(poisonTimer>=1f){poisonTimer=0;poisonTicks--;hp-=poisonDamage;if(hp<=0){lastShadowAttacker=poisonAttacker;Die();return;}}}if(!target)return;float d=Vector3.Distance(transform.position,target.position);if(d<2.2f){attackTimer+=Time.deltaTime;if(attackTimer>2.5f){attackTimer=0;var army=FindObjectOfType<ShadowArmyManager>();bool hitShadow=army&&army.DamageNearestShadow(transform.position,boss?30:12);if(!hitShadow){var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.data.hp=Mathf.Max(0,gm.data.hp-Mathf.Max(1,(boss?18:5)-gm.ArmorReduction));gm.Save();}}}}else if(d<12f)transform.position=Vector3.MoveTowards(transform.position,target.position,1.1f*Time.deltaTime);}
  public void MakeSecretBoss(){secretBoss=true;boss=true;displayName="Abyssal Sovereign";maxHp=Mathf.RoundToInt(maxHp*2.5f);xpReward*=3;coinReward*=3;transform.localScale*=1.35f;}
  public void SetCurrentHealth(int health){maxHp=Mathf.Max(1,health);hp=maxHp;}
  public void ApplyPoison(ShadowArmyManager.Shadow attacker,int damagePerTick,int ticks){poisonAttacker=attacker;poisonDamage=Mathf.Max(1,damagePerTick);poisonTicks=Mathf.Max(poisonTicks,ticks);poisonTimer=0f;}
  public void TakeDamage(int damage){TakeDamage(damage,null);}
  public void TakeDamage(int damage,ShadowArmyManager.Shadow attacker){if(attacker!=null)lastShadowAttacker=attacker;hp-=Mathf.Max(1,damage);if(hp<=0)Die();}
  void Die(){var army=FindObjectOfType<ShadowArmyManager>();if(army&&lastShadowAttacker!=null)army.AwardShadowXp(lastShadowAttacker,xpReward);var gm=ShadowLordGameManager.Instance;if(gm){gm.AddXp(xpReward);gm.AddCoins(coinReward);gm.AddItem(dropId,dropAmount);if(secretBoss){gm.AddItem("abyss_sigil",2);Debug.Log("Abyssal Sovereign dropped 2 Abyss Sigils!");}else if(boss&&Random.value<0.35f){gm.AddItem("abyss_sigil",1);}
    if(Random.value<(boss?.45f:.035f)){string gear=level>=40?(Random.value<.5f?"abyss_staff":"abyss_armor"):level>=15?(Random.value<.5f?"shadow_staff":"bone_armor"):(Random.value<.5f?"shadow_staff":"bone_armor");gm.AddItem(gear,1);Debug.Log("Equipment loot: "+gear);}
    if(boss&&Random.value<.20f)gm.AddItem(level>=40?"abyss_amulet":"soul_ring",1);}var invasion=FindObjectOfType<ShadowLordInvasionManager>();if(invasion)invasion.OnMonsterKilled(monsterId);var guild=FindObjectOfType<ShadowLordGuildManager>();if(guild)guild.OnMonsterKilled(monsterId);Destroy(gameObject);}
 }
}