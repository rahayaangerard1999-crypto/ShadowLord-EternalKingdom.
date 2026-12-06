using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowArmyManager:MonoBehaviour {
  [System.Serializable] public class Shadow { public string monsterName; public int level=1; public int hp=100; public int xp; public bool dead; public GameObject visual; [System.NonSerialized] public float attackTimer; [System.NonSerialized] public ShadowLordMonster target; }
  public List<Shadow> army=new List<Shadow>(); public bool autoFarm=true; public float patrolRadius=24f; public int materials; Vector3 home; Transform player;
  void Start(){var p=GameObject.FindGameObjectWithTag("Player");player=p?p.transform:transform;home=player.position;}
  public bool ExtractMonster(string monsterName,int level=1){if(army.Count>=12)return false;var s=new Shadow{monsterName=monsterName,level=level,hp=80+level*12};s.visual=ShadowLordBootstrap.BuildHumanoid("Undead "+monsterName,home+Random.insideUnitSphere*2f,false);Tint(s.visual);army.Add(s);return true;}
  public bool ExtractMonster(ShadowLordMonster source){if(source==null||army.Count>=12)return false;var clone=Instantiate(source.gameObject,source.transform.position,source.transform.rotation);clone.name="Shadow "+source.displayName;var ai=clone.GetComponent<ShadowLordMonster>();if(ai)Destroy(ai);foreach(var col in clone.GetComponentsInChildren<Collider>())Destroy(col);Tint(clone);var s=new Shadow{monsterName=source.displayName,level=source.level,hp=source.maxHp,visual=clone};army.Add(s);return true;}
  void Tint(GameObject visual){foreach(var renderer in visual.GetComponentsInChildren<Renderer>()){var m=new Material(renderer.sharedMaterial);m.color=new Color(.22f,.10f,.38f);if(m.HasProperty("_EmissionColor")){m.EnableKeyword("_EMISSION");m.SetColor("_EmissionColor",new Color(.35f,.08f,.8f)*1.4f);}renderer.material=m;}}
  public void ShadowKilled(int index){if(index<0||index>=army.Count)return;var s=army[index];s.dead=true;if(s.visual)Destroy(s.visual);army.RemoveAt(index);}
  void Update(){if(!autoFarm||army.Count==0)return;home=player?player.position:home;foreach(var s in army){if(s.dead||!s.visual)continue;if(s.target==null){var monsters=FindObjectsOfType<ShadowLordMonster>();float best=patrolRadius;foreach(var m in monsters){float d=Vector3.Distance(s.visual.transform.position,m.transform.position);if(d<best){best=d;s.target=m;}}}
    if(s.target==null){var patrol=home+new Vector3(Mathf.Sin(Time.time*.18f+s.level)*patrolRadius,0,Mathf.Cos(Time.time*.15f+s.level)*patrolRadius);s.visual.transform.position=Vector3.MoveTowards(s.visual.transform.position,patrol,2f*Time.deltaTime);continue;}
    if(!s.target){s.target=null;continue;}float distance=Vector3.Distance(s.visual.transform.position,s.target.transform.position);if(distance>2.1f)s.visual.transform.position=Vector3.MoveTowards(s.visual.transform.position,s.target.transform.position,2.8f*Time.deltaTime);else{s.attackTimer+=Time.deltaTime;if(s.attackTimer>=1.8f){s.attackTimer=0;s.target.TakeDamage(8+s.level*3);if(!s.target)s.target=null;}}
   }}
 }
}