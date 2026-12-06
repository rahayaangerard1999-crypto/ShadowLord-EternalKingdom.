using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordHUD:MonoBehaviour {
  float refresh;
  void Update(){refresh+=Time.deltaTime;if(refresh<.25f)return;refresh=0;var gm=ShadowLordGameManager.Instance;if(gm==null)return;var army=FindObjectOfType<ShadowArmyManager>();var quest=FindObjectOfType<ShadowLordQuestManager>();foreach(var t in GetComponentsInChildren<Text>(true)){
   if(t.text.StartsWith("NECROMANCER"))t.text="NECROMANCER  Lv. "+gm.data.level+"     HP "+gm.data.hp+"/"+gm.data.maxHp+"     MP "+gm.data.mana+"/"+gm.data.maxMana+"     SHADOWS "+(army?army.army.Count:0)+"     COINS "+gm.data.coins;
   else if(t.text.StartsWith("SHADOW VILLAGE")){var q=quest?quest.Active:null;t.text="SHADOW VILLAGE  |  "+(q!=null?"QUEST: "+q.title+"  ["+quest.ActiveKills+"/"+q.requiredKills+"]":"ALL MAIN QUESTS COMPLETE");}
   else if(t.text.StartsWith("AUTO HUNT"))t.text="AUTO HUNT: "+(army&&army.autoFarm?"ON":"OFF")+"     SHADOW ARMY     INVENTORY     QUESTS";
  }}
 }
}