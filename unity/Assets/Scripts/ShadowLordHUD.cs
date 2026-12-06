using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordHUD:MonoBehaviour {
  float refresh;
  public void ShowHiddenQuestNotice(string message){foreach(var t in GetComponentsInChildren<Text>(true))if(t.text.StartsWith("HIDDEN QUEST")){t.text=message;break;}}
  void Update(){refresh+=Time.deltaTime;if(refresh<.25f)return;refresh=0;var gm=ShadowLordGameManager.Instance;if(gm==null)return;var army=FindObjectOfType<ShadowArmyManager>();var quest=FindObjectOfType<ShadowLordQuestManager>();foreach(var t in GetComponentsInChildren<Text>(true)){
   if(t.text.StartsWith("NECROMANCER")||t.text.StartsWith("ADVENTURER")){string title=gm.data.necromancerAwakened?"NECROMANCER":"ADVENTURER";t.text=title+"  Lv. "+gm.data.level+"     HP "+gm.data.hp+"/"+gm.data.maxHp+"     MP "+gm.data.mana+"/"+gm.data.maxMana+(gm.data.necromancerAwakened?"     SHADOWS "+(army?army.army.Count:0):"     CLASS NOT AWAKENED")+"     COINS "+gm.data.coins;}
   else if(t.text.StartsWith("DESA PEMUTIH")||t.text.StartsWith("SHADOW VILLAGE")){var q=quest?quest.Active:null;t.text="DESA PEMUTIH  |  "+(q!=null?"QUEST: "+q.title+"  ["+quest.ActiveKills+"/"+q.requiredKills+"]":"ALL MAIN QUESTS COMPLETE");}
   else if(t.text.StartsWith("DAILY ")) {var cycles=FindObjectOfType<ShadowLordCycleQuestManager>();if(cycles)t.text=cycles.StatusLine;}
   else if(t.text.StartsWith("WORLD EVENT:")) {var invasion=FindObjectOfType<ShadowLordInvasionManager>();if(invasion)t.text=invasion.StatusLine;}
   else if(t.text.StartsWith("GUILD:")) {var guild=FindObjectOfType<ShadowLordGuildManager>();if(guild)t.text="GUILD: "+guild.StatusLine;}
   else if(t.text.StartsWith("HIDDEN QUEST")){var hidden=FindObjectOfType<ShadowLordHiddenQuestManager>();var activeHidden=hidden?hidden.Active:null;t.text=activeHidden!=null?"HIDDEN QUEST: "+activeHidden.title+" ["+hidden.ActiveKills+"/"+activeHidden.requiredKills+"]":gm.data.completedHiddenQuests.Count>0?"HIDDEN QUESTS COMPLETE: "+gm.data.completedHiddenQuests.Count+"/3":"HIDDEN QUEST: Explore secret locations";}
   else if(t.text.StartsWith("AUTO HUNT"))t.text="AUTO HUNT: "+(army&&army.autoFarm?"ON":"OFF")+"     SHADOW ARMY     INVENTORY     QUESTS";
  }}
 }
}