using System;
using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordHiddenDungeon:MonoBehaviour {
  public bool isExit;
  public Vector3 returnPoint=new Vector3(160,0,35);
  public Vector3 roomPoint=new Vector3(600,0,600);
  public int requiredLevel=30;
  public string requiredQuest="abyss_seal";
  public float cooldownMinutes=30f;
  static ShadowLordMonsterSpawner dungeonSpawner;
  static int activeWave;
  static float nextWaveTime;
  static bool runActive;\n  static bool insideDungeon;
  const string CooldownKey="shadowlord_hidden_dungeon_next_utc";
  void OnTriggerEnter(Collider other){
   if(!other.CompareTag("Player"))return;
   if(isExit){if(insideDungeon){other.transform.position=returnPoint+Vector3.up;runActive=false;insideDungeon=false;activeWave=0;}return;}
   var gm=ShadowLordGameManager.Instance;if(gm==null)return;
   if(gm.data.level<requiredLevel||!gm.data.completedQuests.Contains(requiredQuest)){Debug.Log("Hidden Dungeon sealed: level or quest requirement not met.");return;}
   long next=0;long.TryParse(PlayerPrefs.GetString(CooldownKey,"0"),out next);
   if(DateTime.UtcNow.Ticks<next){Debug.Log("Hidden Dungeon is recovering. Try again later.");return;}
   if(runActive)return;
   PlayerPrefs.SetString(CooldownKey,DateTime.UtcNow.AddMinutes(cooldownMinutes).Ticks.ToString());PlayerPrefs.Save();
   other.transform.position=roomPoint+Vector3.up;
   BeginRun();
  }
  void BeginRun(){
   runActive=true;insideDungeon=true;activeWave=1;nextWaveTime=Time.time+1.5f;
   if(dungeonSpawner==null){var go=new GameObject("Hidden Dungeon Wave Controller");go.transform.position=roomPoint;dungeonSpawner=go.AddComponent<ShadowLordMonsterSpawner>();dungeonSpawner.zoneLevel=35;dungeonSpawner.maxMonsters=0;dungeonSpawner.manualWaves=true;}
   SpawnWave(activeWave);
  }
  void Update(){
   if(!runActive||dungeonSpawner==null||Time.time<nextWaveTime)return;
   if(CountDungeonMonsters()>0)return;
   if(activeWave>=3){runActive=false;activeWave=0;Debug.Log("Hidden Dungeon cleared! Return through the exit portal.");return;}
   activeWave++;nextWaveTime=Time.time+4f;SpawnWave(activeWave);
  }
  int CountDungeonMonsters(){int count=0;foreach(var monster in FindObjectsOfType<ShadowLordMonster>())if(Vector3.Distance(monster.transform.position,roomPoint)<65f)count++;return count;}\n  void SpawnWave(int wave){
   if(dungeonSpawner==null)return;
   if(wave==1){for(int i=0;i<4;i++)dungeonSpawner.Spawn(i%2==0?"skeleton":"abyss_demon");}
   else if(wave==2){for(int i=0;i<5;i++)dungeonSpawner.Spawn(i%2==0?"abyss_demon":"skeleton_guardian");}
   else {dungeonSpawner.Spawn("demon_king");for(int i=0;i<2;i++)dungeonSpawner.Spawn("abyss_demon");}
   Debug.Log("Hidden Dungeon wave "+wave+"/3");
  }
 }
}