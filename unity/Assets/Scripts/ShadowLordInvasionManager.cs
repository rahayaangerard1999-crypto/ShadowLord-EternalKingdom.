using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordInvasionManager:MonoBehaviour {
  public enum EventState { Waiting,WaveOne,WaveTwo,Boss,Victory,Failed }
  public EventState State {get;private set;}=EventState.Waiting;
  public string StatusLine {get;private set;}="VILLAGE INVASION: Preparing";
  public float firstEventDelay=180f,repeatInterval=1200f,eventDuration=240f;
  float elapsed,nextEvent,remaining;int wave;ShadowLordMonsterSpawner spawner;readonly List<ShadowLordMonster> spawned=new List<ShadowLordMonster>();
  bool active;bool rewardGranted;
  void Start(){nextEvent=firstEventDelay;spawner=new GameObject("Village Invasion Spawner").AddComponent<ShadowLordMonsterSpawner>();spawner.manualWaves=true;spawner.zoneLevel=12;spawner.maxMonsters=24;spawner.transform.position=new Vector3(0,0,0);}
  void Update(){elapsed+=Time.deltaTime;if(!active){nextEvent-=Time.deltaTime;if(nextEvent<=0)BeginInvasion();return;}remaining-=Time.deltaTime;if(remaining<=0){EndEvent(false);return;}spawned.RemoveAll(m=>m==null);if(spawned.Count>0)return;AdvanceWave();}
  void BeginInvasion(){active=true;rewardGranted=false;wave=0;remaining=eventDuration;State=EventState.WaveOne;StatusLine="WORLD EVENT: INVASION! Defend Shadow Village";Debug.Log("WORLD EVENT START: SHADOW VILLAGE INVASION");SpawnWave(BuildWave(Mathf.Clamp(4+GetEcosystemThreat()/12,4,9),"wolf","wolf","slime"));}
  int GetEcosystemThreat(){
   int highest=1;foreach(var monster in FindObjectsOfType<ShadowLordMonster>())if(monster!=null)highest=Mathf.Max(highest,monster.level);
   return highest;
  }
  string[] BuildWave(int count,params string[] choices){
   string[] result=new string[count];for(int i=0;i<count;i++)result[i]=choices[Random.Range(0,choices.Length)];return result;
  }
  void SpawnWave(string[] ids){spawned.Clear();foreach(string id in ids){var m=spawner.Spawn(id);if(m==null)continue;Vector2 dir=Random.insideUnitCircle.normalized;if(dir.sqrMagnitude<.1f)dir=Vector2.up;float radius=Random.Range(19f,27f);m.transform.position=new Vector3(dir.x*radius,0,dir.y*radius);spawned.Add(m);}}
  void AdvanceWave(){wave++;if(wave==1){State=EventState.WaveTwo;StatusLine="WORLD EVENT: WAVE 2 - The Gravebound";SpawnWave(BuildWave(Mathf.Clamp(5+GetEcosystemThreat()/10,5,10),"skeleton","skeleton","demon_guard"));}
   else if(wave==2){State=EventState.Boss;StatusLine="WORLD EVENT: BOSS - Demon King";SpawnWave(new[]{"demon_king"});var boss=spawned.Count>0?spawned[0]:null;if(boss!=null){boss.transform.position=new Vector3(0,0,20);int threat=GetEcosystemThreat();boss.InheritStrength(Mathf.Max(boss.level,threat+8));boss.SetCurrentHealth(Mathf.Max(boss.maxHp,5000+threat*250));}}
   else EndEvent(false);
  }
  public void OnMonsterKilled(string id){if(!active||State!=EventState.Boss||id!="demon_king"||rewardGranted)return;rewardGranted=true;var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.AddXp(2500);gm.AddCoins(1500);}EndEvent(true);}
  void EndEvent(bool victory){active=false;State=victory?EventState.Victory:EventState.Failed;StatusLine=victory?"WORLD EVENT: VILLAGE DEFENDED! Rewards claimed":"WORLD EVENT: INVASION ENDED - Village under threat";Debug.Log(StatusLine);foreach(var m in spawned)if(m!=null)Destroy(m.gameObject);spawned.Clear();nextEvent=repeatInterval;}
 }
}