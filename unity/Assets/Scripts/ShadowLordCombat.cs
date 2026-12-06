using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordCombat:MonoBehaviour {
  public float range=5f;public int damage=35;public float cooldown=1.1f;float nextAttack,nextSoulBolt,nextDarkNova,nextSpecialization;
  public void BasicAttack(){if(Time.time<nextAttack)return;nextAttack=Time.time+cooldown;var all=FindObjectsOfType<ShadowLordMonster>();ShadowLordMonster nearest=null;float best=range;foreach(var m in all){float d=Vector3.Distance(transform.position,m.transform.position);if(d<best){best=d;nearest=m;}}if(nearest)nearest.TakeDamage(Mathf.RoundToInt((damage+ShadowLordGameManager.Instance.data.level*3+ShadowLordGameManager.Instance.WeaponDamageBonus)*(1f+ShadowLordGameManager.Instance.data.darkMagicRank*.04f)));}
  public void CastSoulBolt(){var gm=ShadowLordGameManager.Instance;if(!gm||!gm.data.necromancerAwakened||Time.time<nextSoulBolt||gm.data.mana<gm.SoulBoltCost)return;nextSoulBolt=Time.time+3f;gm.data.mana-=gm.SoulBoltCost;gm.Save();var all=FindObjectsOfType<ShadowLordMonster>();ShadowLordMonster nearest=null;float best=12f;foreach(var m in all){float d=Vector3.Distance(transform.position,m.transform.position);if(d<best){best=d;nearest=m;}}if(nearest)nearest.TakeDamage(Mathf.RoundToInt((70+gm.data.level*7+gm.WeaponDamageBonus)*gm.DarkMagicMultiplier));}
  public void CastDarkNova(){var gm=ShadowLordGameManager.Instance;if(!gm||!gm.data.necromancerAwakened||Time.time<nextDarkNova||gm.data.mana<gm.DarkNovaCost)return;nextDarkNova=Time.time+9f;gm.data.mana-=gm.DarkNovaCost;gm.Save();foreach(var m in FindObjectsOfType<ShadowLordMonster>())if(Vector3.Distance(transform.position,m.transform.position)<6f)m.TakeDamage(Mathf.RoundToInt((45+gm.data.level*5+gm.WeaponDamageBonus)*gm.DarkMagicMultiplier));}
  public void CastSpecializationSkill(){
   var gm=ShadowLordGameManager.Instance;if(gm==null||!gm.data.necromancerAwakened||Time.time<nextSpecialization)return;
   string path=gm.data.necromancerSpecialization;
   if(path=="Shadow Monarch"){
    const int cost=30;if(gm.data.mana<cost)return;
    var army=FindObjectOfType<ShadowArmyManager>();if(army==null||army.army.Count==0)return;
    gm.data.mana-=cost;gm.Save();nextSpecialization=Time.time+20f;army.ActivateMonarchCommand(10f,1.5f);
   }else if(path=="Plague Necromancer"){
    const int cost=35;if(gm.data.mana<cost)return;
    var targets=FindObjectsOfType<ShadowLordMonster>();bool hit=false;
    foreach(var monster in targets)if(monster&&Vector3.Distance(transform.position,monster.transform.position)<=7f){
     monster.ApplyPoison(null,Mathf.Max(8,gm.data.level*2),5);
     monster.TakeDamage(15+gm.data.level*2);hit=true;
    }
    if(!hit)return;gm.data.mana-=cost;gm.Save();nextSpecialization=Time.time+18f;
   }
  }
  public void ShadowExtraction(){var progression=ShadowLordGameManager.Instance;if(progression==null||!progression.data.necromancerAwakened)return;var all=FindObjectsOfType<ShadowLordMonster>();ShadowLordMonster nearest=null;float best=3.5f;foreach(var m in all){float d=Vector3.Distance(transform.position,m.transform.position);if(d<best){best=d;nearest=m;}}if(nearest){var army=FindObjectOfType<ShadowArmyManager>();if(nearest.boss&&!nearest.CanBeExtracted)return;if(army&&army.ExtractMonster(nearest))Destroy(nearest.gameObject);}}
 }
}