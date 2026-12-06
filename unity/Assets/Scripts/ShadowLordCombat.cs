using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordCombat:MonoBehaviour {
  public float range=5f;public int damage=35;public float cooldown=1.1f;float nextAttack;
  public void BasicAttack(){if(Time.time<nextAttack)return;nextAttack=Time.time+cooldown;var all=FindObjectsOfType<ShadowLordMonster>();ShadowLordMonster nearest=null;float best=range;foreach(var m in all){float d=Vector3.Distance(transform.position,m.transform.position);if(d<best){best=d;nearest=m;}}if(nearest)nearest.TakeDamage(damage+ShadowLordGameManager.Instance.data.level*3);}
  public void ShadowExtraction(){var all=FindObjectsOfType<ShadowLordMonster>();ShadowLordMonster nearest=null;float best=3.5f;foreach(var m in all){float d=Vector3.Distance(transform.position,m.transform.position);if(d<best){best=d;nearest=m;}}if(nearest){var army=FindObjectOfType<ShadowArmyManager>();if(army&&army.ExtractMonster(nearest.displayName,nearest.level))Destroy(nearest.gameObject);}}
 }
}