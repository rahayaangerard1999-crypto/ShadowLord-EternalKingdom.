using System;
using UnityEngine;
namespace ShadowLord {
 [Serializable] public class QuestCycleSave {
  public string dailyKey="",weeklyKey="";
  public int[] dailyKills=new int[3],weeklyKills=new int[3];
  public bool[] dailyClaimed=new bool[3],weeklyClaimed=new bool[3];
  public bool secretBossClaimed=false;
 }
 public sealed class ShadowLordCycleQuestManager:MonoBehaviour {
  static readonly string[] dailyIds={"slime","wolf","skeleton"};
  static readonly string[] dailyNames={"Slime Cleanup","Wolf Hunt","Restless Bones"};
  static readonly int[] dailyGoals={10,8,8};
  static readonly string[] weeklyIds={"slime","wolf","skeleton"};
  static readonly string[] weeklyNames={"Slime Extermination","Predator Control","Graveyard Purge"};
  static readonly int[] weeklyGoals={40,30,25};
  public QuestCycleSave save=new QuestCycleSave();
  public string StatusLine {get;private set;}="DAILY QUESTS: Hunt monsters";
  string CurrentDay=>DateTime.UtcNow.ToString("yyyy-MM-dd");
  string CurrentWeek {get {var d=DateTime.UtcNow.Date;int delta=((int)d.DayOfWeek+6)%7;return d.AddDays(-delta).ToString("yyyy-MM-dd");}}
  void Start(){Load();RefreshCycle();}
  void Update(){RefreshCycle();}
  void RefreshCycle(){bool changed=false;if(save.dailyKey!=CurrentDay){save.dailyKey=CurrentDay;save.dailyKills=new int[3];save.dailyClaimed=new bool[3];changed=true;}if(save.weeklyKey!=CurrentWeek){save.weeklyKey=CurrentWeek;save.weeklyKills=new int[3];save.weeklyClaimed=new bool[3];save.secretBossClaimed=false;changed=true;}if(changed)Save();StatusLine=BuildStatus();}
  public void OnMonsterKilled(string monsterId){if(string.IsNullOrEmpty(monsterId))return;RefreshCycle();var gm=ShadowLordGameManager.Instance;if(gm==null)return;
   for(int i=0;i<dailyIds.Length;i++)if(monsterId==dailyIds[i]&&!save.dailyClaimed[i]){save.dailyKills[i]++;if(save.dailyKills[i]>=dailyGoals[i]){save.dailyClaimed[i]=true;gm.AddXp(150);gm.AddCoins(80);Debug.Log("DAILY QUEST COMPLETE: "+dailyNames[i]);}}
   for(int i=0;i<weeklyIds.Length;i++)if(monsterId==weeklyIds[i]&&!save.weeklyClaimed[i]){save.weeklyKills[i]++;if(save.weeklyKills[i]>=weeklyGoals[i]){save.weeklyClaimed[i]=true;gm.AddXp(1200);gm.AddCoins(500);Debug.Log("WEEKLY QUEST COMPLETE: "+weeklyNames[i]);}}
   if(monsterId=="demon_king"&&!save.secretBossClaimed){save.secretBossClaimed=true;gm.AddXp(4000);gm.AddCoins(2000);gm.AddItem("abyss_sigil",3);Debug.Log("SECRET BOSS QUEST COMPLETE: King of the Abyss");}
   Save();StatusLine=BuildStatus();
  }
  string BuildStatus(){int d=0,w=0;for(int i=0;i<3;i++){if(save.dailyClaimed[i])d++;if(save.weeklyClaimed[i])w++;}return "DAILY "+d+"/3  |  WEEKLY "+w+"/3  |  SECRET BOSS "+(save.secretBossClaimed?"CLEARED":"DEMON KING");}
  public string GetDetails(){RefreshCycle();string s="DAILY QUESTS\n";for(int i=0;i<3;i++)s+=dailyNames[i]+": "+Mathf.Min(save.dailyKills[i],dailyGoals[i])+"/"+dailyGoals[i]+(save.dailyClaimed[i]?"  COMPLETE":"")+"\n";s+="\nWEEKLY QUESTS\n";for(int i=0;i<3;i++)s+=weeklyNames[i]+": "+Mathf.Min(save.weeklyKills[i],weeklyGoals[i])+"/"+weeklyGoals[i]+(save.weeklyClaimed[i]?"  COMPLETE":"")+"\n";s+="\nSECRET: Defeat Demon King - "+(save.secretBossClaimed?"COMPLETE":"INCOMPLETE");return s;}
  void Load(){string json=PlayerPrefs.GetString("shadowlord_cycle_quests","");if(!string.IsNullOrEmpty(json)){try{save=JsonUtility.FromJson<QuestCycleSave>(json)??new QuestCycleSave();}catch{save=new QuestCycleSave();}}if(save.dailyKills==null||save.dailyKills.Length!=3)save.dailyKills=new int[3];if(save.weeklyKills==null||save.weeklyKills.Length!=3)save.weeklyKills=new int[3];if(save.dailyClaimed==null||save.dailyClaimed.Length!=3)save.dailyClaimed=new bool[3];if(save.weeklyClaimed==null||save.weeklyClaimed.Length!=3)save.weeklyClaimed=new bool[3];}
  void Save(){PlayerPrefs.SetString("shadowlord_cycle_quests",JsonUtility.ToJson(save));PlayerPrefs.Save();}
 }
}