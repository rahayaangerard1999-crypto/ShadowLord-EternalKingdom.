using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordMonster:MonoBehaviour {
  public string monsterId="slime"; public string displayName="Forest Slime"; public int level=1,maxHp=50,xpReward=25,coinReward=8; public string dropId="slime_gel"; public int dropAmount=1; public bool boss=false; public int CurrentHp=>hp; public bool CanBeExtracted=>!boss||hp<=Mathf.CeilToInt(maxHp*.25f);
  int hp; float attackTimer; Transform target; ShadowArmyManager.Shadow lastShadowAttacker; float poisonTimer; int poisonTicks; int poisonDamage; ShadowArmyManager.Shadow poisonAttacker;
  public void Configure(string id,string title,int lv,int health,int xp,int coins,string drop,bool isBoss=false){monsterId=id;displayName=title;level=lv;maxHp=health;hp=health;xpReward=xp;coinReward=coins;dropId=drop;boss=isBoss;}
  void Start(){hp=maxHp;var p=GameObject.FindGameObjectWithTag("Player");if(p)target=p.transform;}
  void Update(){if(poisonTicks>0){poisonTimer+=Time.deltaTime;if(poisonTimer>=1f){poisonTimer=0;poisonTicks--;hp-=poisonDamage;if(hp<=0){lastShadowAttacker=poisonAttacker;Die();return;}}}if(!target)return;float d=Vector3.Distance(transform.position,target.position);if(d<2.2f){attackTimer+=Time.deltaTime;if(attackTimer>2.5f){attackTimer=0;var army=FindObjectOfType<ShadowArmyManager>();bool hitShadow=army&&army.DamageNearestShadow(transform.position,boss?30:12);if(!hitShadow){var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.data.hp=Mathf.Max(0,gm.data.hp-(boss?18:5));gm.Save();}}}}else if(d<12f)transform.position=Vector3.MoveTowards(transform.position,target.position,1.1f*Time.deltaTime);}
  public void ApplyPoison(ShadowArmyManager.Shadow attacker,int damagePerTick,int ticks){poisonAttacker=attacker;poisonDamage=Mathf.Max(1,damagePerTick);poisonTicks=Mathf.Max(poisonTicks,ticks);poisonTimer=0f;}
  public void TakeDamage(int damage){TakeDamage(damage,null);}
  public void TakeDamage(int damage,ShadowArmyManager.Shadow attacker){if(attacker!=null)lastShadowAttacker=attacker;hp-=Mathf.Max(1,damage);if(hp<=0)Die();}
  void Die(){var army=FindObjectOfType<ShadowArmyManager>();if(army&&lastShadowAttacker!=null)army.AwardShadowXp(lastShadowAttacker,xpReward);var gm=ShadowLordGameManager.Instance;if(gm){gm.AddXp(xpReward);gm.AddCoins(coinReward);gm.AddItem(dropId,dropAmount);}var q=FindObjectOfType<ShadowLordQuestManager>();if(q)q.OnMonsterKilled(monsterId);Destroy(gameObject);}
 }
}