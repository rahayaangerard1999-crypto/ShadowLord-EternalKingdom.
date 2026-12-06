using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordCombat:MonoBehaviour {
  public float range=5f;public int damage=35;public float cooldown=1.1f;float nextAttack,nextSoulBolt,nextDarkNova;
  public void BasicAttack(){if(Time.time<nextAttack)return;nextAttack=Time.time+cooldown;var all=FindObjectsOfType<ShadowLordMonster>();ShadowLordMonster nearest=null;float best=range;foreach(var m in all){float d=Vector3.Distance(transform.position,m.transform.position);if(d<best){best=d;nearest=m;}}if(nearest)nearest.TakeDamage(damage+ShadowLordGameManager.Instance.data.level*3);}
  public void CastSoulBolt(){var gm=ShadowLordGameManager.Instance;if(!gm||Time.time<nextSoulBolt||gm.data.mana<15)return;nextSoulBolt=Time.time+3f;gm.data.mana-=15;gm.Save();var all=FindObjectsOfType<ShadowLordMonster>();ShadowLordMonster nearest=null;float best=12f;foreach(var m in all){float d=Vector3.Distance(transform.position,m.transform.position);if(d<best){best=d;nearest=m;}}if(nearest)nearest.TakeDamage(70+gm.data.level*7);}
  public void CastDarkNova(){var gm=ShadowLordGameManager.Instance;if(!gm||Time.time<nextDarkNova||gm.data.mana<35)return;nextDarkNova=Time.time+9f;gm.data.mana-=35;gm.Save();foreach(var m in FindObjectsOfType<ShadowLordMonster>())if(Vector3.Distance(transform.position,m.transform.position)<6f)m.TakeDamage(45+gm.data.level*5);}
  public void ShadowExtraction(){var all=FindObjectsOfType<ShadowLordMonster>();ShadowLordMonster nearest=null;float best=3.5f;foreach(var m in all){float d=Vector3.Distance(transform.position,m.transform.position);if(d<best){best=d;nearest=m;}}if(nearest){var army=FindObjectOfType<ShadowArmyManager>();if(nearest.boss&&!nearest.CanBeExtracted)return;if(army&&army.ExtractMonster(nearest))Destroy(nearest.gameObject);}}
 }
}