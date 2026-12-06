using System;
using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 [Serializable] public class QuestData {public string id,title,targetMonster;public int requiredKills,rewardXp,rewardCoins;}
 public sealed class ShadowLordQuestManager:MonoBehaviour {
  public QuestData[] quests={new QuestData{id="first_hunt",title="First Hunt",targetMonster="slime",requiredKills=3,rewardXp=120,rewardCoins=50},new QuestData{id="forest_boss",title="Silence the Forest",targetMonster="wolf_boss",requiredKills=1,rewardXp=500,rewardCoins=250},new QuestData{id="cemetery_guardian",title="Restless Guardian",targetMonster="skeleton_guardian",requiredKills=1,rewardXp=900,rewardCoins=400},new QuestData{id="abyss_seal",title="Seal the Abyss",targetMonster="abyss_demon",requiredKills=1,rewardXp=1600,rewardCoins=700},new QuestData{id="kingdom_fall",title="The Fallen Crown",targetMonster="demon_king",requiredKills=1,rewardXp=3000,rewardCoins=1500}};
  Dictionary<string,int> progress=new Dictionary<string,int>();int active;
  public QuestData Active=>active<quests.Length?quests[active]:null;
  void Start(){Advance();}
  public void OnMonsterKilled(string id){var q=Active;if(q==null||q.targetMonster!=id)return;if(!progress.ContainsKey(q.id))progress[q.id]=0;progress[q.id]++;if(progress[q.id]>=q.requiredKills){var gm=ShadowLordGameManager.Instance;if(gm){gm.data.completedQuests.Add(q.id);gm.AddXp(q.rewardXp);gm.AddCoins(q.rewardCoins);}active++;Advance();}}
  void Advance(){while(active<quests.Length&&ShadowLordGameManager.Instance!=null&&ShadowLordGameManager.Instance.data.completedQuests.Contains(quests[active].id))active++;}
 }
}