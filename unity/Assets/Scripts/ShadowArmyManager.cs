using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowArmyManager:MonoBehaviour {
  public enum Formation { Follow, Guard, Hunt }
  public enum ShadowRarity { Common, Rare, Epic, Legendary, Mythic }
  [System.Serializable] public class Shadow { public string monsterName; public string monsterId=""; public int level=1; public int hp=100; public int xp; public bool dead; public bool bossShadow; public ShadowRarity rarity; public float powerMultiplier=1f; public GameObject visual; [System.NonSerialized] public float attackTimer; [System.NonSerialized] public ShadowLordMonster target; public int evolutionStage; [System.NonSerialized] public float skillTimer; }
  public List<Shadow> army=new List<Shadow>(); public bool autoFarm=false; public Formation formation=Formation.Hunt; public float patrolRadius=24f; public int materials; public float commandPowerMultiplier=1f; float commandUntil; Vector3 home; Transform player;
  void Start(){var p=GameObject.FindGameObjectWithTag("Player");player=p?p.transform:transform;home=player.position;LoadArmy();}
  public bool ExtractMonster(string monsterName,int level=1){if(ShadowLordGameManager.Instance==null||!ShadowLordGameManager.Instance.data.necromancerAwakened)return false;if(army.Count>=ShadowLordGameManager.Instance.MaxShadowSlots)return false;var s=new Shadow{monsterName=monsterName,level=level,hp=80+level*12};AssignRarity(s);s.powerMultiplier*=ShadowLordGameManager.Instance.ShadowPowerMultiplier;s.hp=Mathf.RoundToInt(s.hp*s.powerMultiplier);s.visual=ShadowLordBootstrap.BuildHumanoid("Undead "+monsterName,home+Random.insideUnitSphere*2f,false);Tint(s.visual);if(s.visual)s.visual.transform.localScale*=RarityScale(s.rarity);army.Add(s);SaveArmy();return true;}
  public bool ExtractMonster(ShadowLordMonster source){if(ShadowLordGameManager.Instance==null||!ShadowLordGameManager.Instance.data.necromancerAwakened)return false;if(source==null||army.Count>=ShadowLordGameManager.Instance.MaxShadowSlots)return false;var clone=Instantiate(source.gameObject,source.transform.position,source.transform.rotation);var shadowAnimator=clone.GetComponent<ShadowLordMonsterAnimator>();if(shadowAnimator)shadowAnimator.SetShadowMode();clone.name="Shadow "+source.displayName;var ai=clone.GetComponent<ShadowLordMonster>();if(ai)Destroy(ai);foreach(var col in clone.GetComponentsInChildren<Collider>())Destroy(col);Tint(clone);var s=new Shadow{monsterName=source.displayName,monsterId=source.monsterId,level=source.level,hp=source.maxHp,visual=clone,bossShadow=source.boss};AssignRarity(s);s.powerMultiplier*=ShadowLordGameManager.Instance.ShadowPowerMultiplier;s.hp=Mathf.RoundToInt(s.hp*s.powerMultiplier*(s.bossShadow?2f:1f));if(s.visual)s.visual.transform.localScale*=RarityScale(s.rarity);army.Add(s);SaveArmy();Debug.Log("SHADOW RAISED: "+source.displayName+" ["+s.rarity+"]");return true;}
  public bool RaiseFromDefeatedMonster(ShadowLordMonster source){var gm=ShadowLordGameManager.Instance;if(gm==null||!gm.data.necromancerAwakened||source==null)return false;if(army.Count>=gm.MaxShadowSlots){Debug.Log("SHADOW ARMY FULL: "+army.Count+"/"+gm.MaxShadowSlots);return false;}return ExtractMonster(source);}
  void AssignRarity(Shadow s){if(s.bossShadow){s.rarity=Random.Range(0,100)<20?ShadowRarity.Mythic:ShadowRarity.Legendary;s.powerMultiplier=RarityPower(s.rarity)*1.5f;return;}int roll=Random.Range(0,10000);if(roll<6000)s.rarity=ShadowRarity.Common;else if(roll<8500)s.rarity=ShadowRarity.Rare;else if(roll<9500)s.rarity=ShadowRarity.Epic;else if(roll<9900)s.rarity=ShadowRarity.Legendary;else s.rarity=ShadowRarity.Mythic;s.powerMultiplier=RarityPower(s.rarity);}
  float RarityPower(ShadowRarity rarity){switch(rarity){case ShadowRarity.Rare:return 1.15f;case ShadowRarity.Epic:return 1.35f;case ShadowRarity.Legendary:return 1.65f;case ShadowRarity.Mythic:return 2f;default:return 1f;}}
  float RarityScale(ShadowRarity rarity){return 1f+(RarityPower(rarity)-1f)*.22f;}
  public string GetRarityLabel(Shadow s){return s==null?"COMMON":s.rarity.ToString().ToUpperInvariant();}
  void Tint(GameObject visual){foreach(var renderer in visual.GetComponentsInChildren<Renderer>()){var m=new Material(renderer.sharedMaterial);Color baseColor=m.color;m.color=Color.Lerp(baseColor,new Color(.30f,.12f,.52f),.58f);if(m.HasProperty("_EmissionColor")){m.EnableKeyword("_EMISSION");m.SetColor("_EmissionColor",new Color(.35f,.08f,.8f)*1.1f);}renderer.material=m;}}
  public bool DamageNearestShadow(Vector3 position,int damage){int nearest=-1;float best=2.8f;for(int i=0;i<army.Count;i++){var s=army[i];if(s.dead||!s.visual)continue;float d=Vector3.Distance(position,s.visual.transform.position);if(GetShadowKind(s)=="guardian")d=Mathf.Max(0f,d-2.2f);if(d<best){best=d;nearest=i;}}if(nearest<0)return false;army[nearest].hp-=damage;if(army[nearest].hp<=0)ShadowKilled(nearest);else SaveArmy();return true;}
  public void AwardShadowXp(Shadow attacker,int amount){if(attacker==null||!army.Contains(attacker))return;attacker.xp+=Mathf.Max(1,amount);while(attacker.level<50&&attacker.xp>=attacker.level*60){attacker.xp-=attacker.level*60;attacker.level++;attacker.hp+=18;if(attacker.visual)attacker.visual.transform.localScale*=1.035f;if(attacker.level>=5&&attacker.evolutionStage==0){attacker.evolutionStage=1;attacker.monsterName="Awakened "+attacker.monsterName;if(attacker.visual)attacker.visual.name="Awakened Shadow "+attacker.monsterName;ApplyEvolution(attacker);}if(attacker.level>=15&&attacker.evolutionStage==1){attacker.evolutionStage=2;attacker.monsterName="Abyssal "+attacker.monsterName;if(attacker.visual)attacker.visual.name="Abyssal Shadow "+attacker.monsterName;ApplyEvolution(attacker);}}SaveArmy();}
  public void ShadowKilled(int index){if(index<0||index>=army.Count)return;var s=army[index];s.dead=true;if(s.visual)Destroy(s.visual);army.RemoveAt(index);SaveArmy();}
  public void ActivateMonarchCommand(float duration,float multiplier){var gm=ShadowLordGameManager.Instance;if(gm==null||gm.data.necromancerSpecialization!="Shadow Monarch")return;commandPowerMultiplier=Mathf.Max(1f,multiplier);commandUntil=Time.time+Mathf.Max(1f,duration);SaveArmy();}
  public void SetAutoFarm(bool enabled){autoFarm=enabled&&ShadowLordGameManager.Instance!=null&&ShadowLordGameManager.Instance.data.necromancerAwakened;SaveArmy();}
  public void SetFormation(Formation value){formation=value;if(value==Formation.Hunt)autoFarm=true;if(value==Formation.Follow)foreach(var s in army)s.target=null;SaveArmy();}
  public void SetPatrolRadius(float radius){patrolRadius=Mathf.Clamp(radius,8f,40f);SaveArmy();}
  public void RecallAll(){foreach(var s in army){if(s.visual)s.visual.transform.position=home;if(s.target)s.target=null;s.attackTimer=0f;}SaveArmy();}
  void OnApplicationPause(bool paused){if(paused)SaveArmy();}
  void OnApplicationQuit(){SaveArmy();}
  void SaveArmy(){var gm=ShadowLordGameManager.Instance;if(gm==null||gm.data==null)return;gm.data.shadowArmy=new List<ShadowSaveData>();foreach(var s in army){if(s==null||s.dead)continue;gm.data.shadowArmy.Add(new ShadowSaveData{monsterName=s.monsterName,monsterId=s.monsterId,level=s.level,hp=s.hp,xp=s.xp,bossShadow=s.bossShadow,rarity=(int)s.rarity,powerMultiplier=s.powerMultiplier,evolutionStage=s.evolutionStage});}gm.data.shadowAutoFarm=autoFarm;gm.data.shadowFormation=(int)formation;gm.data.shadowPatrolRadius=patrolRadius;gm.Save();}
  void LoadArmy(){var gm=ShadowLordGameManager.Instance;if(gm==null||gm.data==null)return;autoFarm=gm.data.shadowAutoFarm&&gm.data.necromancerAwakened;formation=(Formation)Mathf.Clamp(gm.data.shadowFormation,0,2);patrolRadius=Mathf.Clamp(gm.data.shadowPatrolRadius,8f,40f);if(!gm.data.necromancerAwakened||gm.data.shadowArmy==null)return;var spawners=FindObjectsOfType<ShadowLordMonsterSpawner>();foreach(var saved in gm.data.shadowArmy){if(saved==null||army.Count>=gm.MaxShadowSlots)break;GameObject visual=null;if(spawners.Length>0&&!string.IsNullOrEmpty(saved.monsterId)){var source=spawners[0].Spawn(saved.monsterId);if(source){visual=source.gameObject;Destroy(source);foreach(var col in visual.GetComponentsInChildren<Collider>())Destroy(col);visual.name="Shadow "+saved.monsterName;visual.transform.position=home+Random.insideUnitSphere*2f;visual.transform.position=new Vector3(visual.transform.position.x,home.y,visual.transform.position.z);var restoredAnimator=visual.GetComponent<ShadowLordMonsterAnimator>();if(restoredAnimator){restoredAnimator.Configure(saved.monsterId,saved.bossShadow);restoredAnimator.SetShadowMode();}Tint(visual);}}if(visual==null){Debug.LogWarning("Could not restore shadow visual: "+saved.monsterId);continue;}var shadow=new Shadow{monsterName=saved.monsterName,monsterId=saved.monsterId,level=Mathf.Max(1,saved.level),hp=Mathf.Max(1,saved.hp),xp=Mathf.Max(0,saved.xp),bossShadow=saved.bossShadow,rarity=(ShadowRarity)Mathf.Clamp(saved.rarity,0,4),powerMultiplier=Mathf.Max(.1f,saved.powerMultiplier),evolutionStage=Mathf.Clamp(saved.evolutionStage,0,2),visual=visual};visual.transform.localScale*=RarityScale(shadow.rarity);if(shadow.evolutionStage>0)ApplyEvolution(shadow);army.Add(shadow);}Debug.Log("RESTORED SHADOW ARMY: "+army.Count);}
  public string GetShadowKind(Shadow s){if(s==null)return "unknown";string id=(string.IsNullOrEmpty(s.monsterId)?s.monsterName:s.monsterId).ToLowerInvariant();if(id.Contains("wolf"))return "wolf";if(id.Contains("guardian"))return "guardian";if(id.Contains("skeleton"))return "skeleton";if(id.Contains("slime"))return "slime";if(id.Contains("demon")||id.Contains("king")||id.Contains("abyss"))return "demon";return "unknown";}
  public string GetShadowSkill(Shadow s){if(s!=null&&s.bossShadow)return s.evolutionStage>=2?"Abyssal Cataclysm":s.evolutionStage>=1?"Awakened Cataclysm":"Cataclysm";string skill;switch(GetShadowKind(s)){case "wolf":skill="Predator Pounce";break;case "skeleton":skill="Bone Cleave";break;case "guardian":skill="Guardian Slam";break;case "slime":skill="Corrosive Venom";break;case "demon":skill="Abyss Flame";break;default:skill="Dark Strike";break;}return s!=null&&s.evolutionStage>=2?"Abyssal "+skill:s!=null&&s.evolutionStage>=1?"Awakened "+skill:skill;}
  public string GetEvolutionLabel(Shadow s){if(s==null||s.evolutionStage<=0)return "BASE";return s.evolutionStage>=2?"ABYSSAL":"AWAKENED";}
  void ApplyEvolution(Shadow s){if(s==null)return;if(s.evolutionStage>=1&&s.visual)s.visual.transform.localScale*=1.08f;if(s.evolutionStage>=2&&s.visual)s.visual.transform.localScale*=1.14f;}
  void Update(){
   home=player?player.position:home;
   if(army.Count==0)return;
   for(int i=0;i<army.Count;i++){
    var s=army[i];if(s.dead||!s.visual)continue;
    if(formation==Formation.Follow){
     if(s.target)s.target=null;
     Vector3 offset=new Vector3(((i%3)-1)*1.8f,0,-2.2f-(i/3)*1.5f);
     Vector3 followPoint=(player?player.position:home)+offset;
     s.visual.transform.position=Vector3.MoveTowards(s.visual.transform.position,followPoint,4.2f*Time.deltaTime);
     continue;
    }
    if(!autoFarm)continue;
    float allowedRadius=formation==Formation.Guard?10f:patrolRadius;
    if(Vector3.Distance(s.visual.transform.position,home)>allowedRadius){
     s.target=null;
     s.visual.transform.position=Vector3.MoveTowards(s.visual.transform.position,home,4f*Time.deltaTime);
     continue;
    }
    if(s.target==null){
     var monsters=FindObjectsOfType<ShadowLordMonster>();float best=allowedRadius;
     foreach(var m in monsters){
      if(Vector3.Distance(home,m.transform.position)>allowedRadius)continue;
      float d=Vector3.Distance(s.visual.transform.position,m.transform.position);
      if(d<best){best=d;s.target=m;}
     }
    }
    if(s.target==null){
     if(formation==Formation.Hunt){
      var patrol=home+new Vector3(Mathf.Sin(Time.time*.18f+s.level)*patrolRadius,0,Mathf.Cos(Time.time*.15f+s.level)*patrolRadius);
      s.visual.transform.position=Vector3.MoveTowards(s.visual.transform.position,patrol,2f*Time.deltaTime);
     } else {
      s.visual.transform.position=Vector3.MoveTowards(s.visual.transform.position,home+new Vector3((i%3-1)*1.5f,0,-2f),2.5f*Time.deltaTime);
     }
     continue;
    }
    if(!s.target){s.target=null;continue;}
    float distance=Vector3.Distance(s.visual.transform.position,s.target.transform.position);
    if(distance>2.1f)s.visual.transform.position=Vector3.MoveTowards(s.visual.transform.position,s.target.transform.position,2.8f*Time.deltaTime);
    else{s.attackTimer+=Time.deltaTime;s.skillTimer+=Time.deltaTime;if(s.attackTimer>=1.8f){s.attackTimer=0;int baseDamage=Mathf.RoundToInt((8+s.level*3)*s.powerMultiplier*commandPowerMultiplier*(s.evolutionStage>=1?1.10f:1f));string kind=GetShadowKind(s);bool skillReady=s.skillTimer>=(s.bossShadow?8f:5f);if(skillReady){s.skillTimer=0;if(s.bossShadow){Vector3 impact=s.target.transform.position;int burst=Mathf.RoundToInt(baseDamage*(s.evolutionStage>=2?2.4f:1.8f));foreach(var enemy in FindObjectsOfType<ShadowLordMonster>())if(enemy&&Vector3.Distance(impact,enemy.transform.position)<=5.5f)enemy.TakeDamage(burst,s);}else if(kind=="wolf"){s.target.TakeDamage(baseDamage*(s.evolutionStage>=2?3:2),s);}else if(kind=="skeleton"){var primary=s.target;Vector3 impact=primary.transform.position;primary.TakeDamage(baseDamage,s);var nearby=FindObjectsOfType<ShadowLordMonster>();float radius=s.evolutionStage>=2?4.5f:3.2f;int splash=Mathf.Max(1,baseDamage*(s.evolutionStage>=2?5:2)/(s.evolutionStage>=2?6:3));foreach(var other in nearby)if(other&&other!=primary&&Vector3.Distance(impact,other.transform.position)<=radius)other.TakeDamage(splash,s);}else if(kind=="guardian"){s.target.TakeDamage(Mathf.RoundToInt(baseDamage*(s.evolutionStage>=2?2.2f:1.6f)),s);}else if(kind=="demon"){Vector3 impact=s.target.transform.position;int flame=Mathf.RoundToInt(baseDamage*(s.evolutionStage>=2?2.1f:1.5f));foreach(var enemy in FindObjectsOfType<ShadowLordMonster>())if(enemy&&Vector3.Distance(impact,enemy.transform.position)<=4f)enemy.TakeDamage(flame,s);}else{int ticks=s.evolutionStage>=2?6:4;int poison=Mathf.Max(2,baseDamage/3);s.target.ApplyPoison(s,poison,ticks);s.target.TakeDamage(baseDamage,s);}}else{s.target.TakeDamage(baseDamage,s);}if(!s.target)s.target=null;}}
   }
  }
 }
}