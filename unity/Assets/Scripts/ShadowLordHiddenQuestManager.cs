using System;
using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 [Serializable] public class HiddenQuestData {public string id,title,targetMonster,rewardItem;public int requiredLevel,requiredKills,rewardXp,rewardCoins,rewardItemAmount;}
 public sealed class ShadowLordHiddenQuestManager:MonoBehaviour {
  public HiddenQuestData[] quests={
   new HiddenQuestData{id="whispering_echo",title="Echoes Beneath the Roots",targetMonster="wolf",requiredLevel=8,requiredKills=5,rewardXp=350,rewardCoins=180,rewardItem="wolf_fang",rewardItemAmount=4},
   new HiddenQuestData{id="forgotten_oath",title="The Forgotten Oath",targetMonster="skeleton",requiredLevel=22,requiredKills=6,rewardXp=750,rewardCoins=350,rewardItem="iron_ore",rewardItemAmount=6},
   new HiddenQuestData{id="abyss_whisper",title="Whispers from Below",targetMonster="abyss_demon",requiredLevel=35,requiredKills=3,rewardXp=1400,rewardCoins=650,rewardItem="abyss_sigil",rewardItemAmount=1}
  };
  Dictionary<string,int> progress=new Dictionary<string,int>();HiddenQuestData active;
  public HiddenQuestData Active=>active;
  public int ActiveKills=>active!=null&&progress.ContainsKey(active.id)?progress[active.id]:0;
  void Start(){var gm=ShadowLordGameManager.Instance;if(gm==null)return;if(gm.data.completedHiddenQuests==null)gm.data.completedHiddenQuests=new List<string>();if(!string.IsNullOrEmpty(gm.data.activeHiddenQuestId)){foreach(var q in quests)if(q.id==gm.data.activeHiddenQuestId){active=q;progress[q.id]=Mathf.Max(0,gm.data.activeHiddenQuestKills);break;}}}
  public bool Discover(string id){var gm=ShadowLordGameManager.Instance;if(gm==null||active!=null)return false;foreach(var q in quests){if(q.id!=id)continue;if(gm.data.level<q.requiredLevel||gm.data.completedHiddenQuests.Contains(id))return false;active=q;progress[id]=0;gm.data.activeHiddenQuestId=id;gm.data.activeHiddenQuestKills=0;gm.Save();Debug.Log("HIDDEN QUEST DISCOVERED: "+q.title);return true;}return false;}
  public void OnMonsterKilled(string id){if(active==null||active.targetMonster!=id)return;progress[active.id]=ActiveKills+1;var gm=ShadowLordGameManager.Instance;if(gm==null)return;gm.data.activeHiddenQuestId=active.id;gm.data.activeHiddenQuestKills=progress[active.id];if(progress[active.id]>=active.requiredKills){gm.data.completedHiddenQuests.Add(active.id);gm.data.activeHiddenQuestId="";gm.data.activeHiddenQuestKills=0;gm.AddXp(active.rewardXp);gm.AddCoins(active.rewardCoins);if(!string.IsNullOrEmpty(active.rewardItem))gm.AddItem(active.rewardItem,active.rewardItemAmount);Debug.Log("HIDDEN QUEST COMPLETE: "+active.title);active=null;}gm.Save();}
 }
}