using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordHUD:MonoBehaviour {
  float refresh;
  void Update(){
   refresh+=Time.deltaTime;if(refresh<.25f)return;refresh=0;
   var gm=ShadowLordGameManager.Instance;if(gm==null)return;
   var army=FindObjectOfType<ShadowArmyManager>();
   foreach(var t in GetComponentsInChildren<Text>(true)){
    if(t.text.StartsWith("NECROMANCER")||t.text.StartsWith("ADVENTURER")){
     string title=gm.data.necromancerAwakened?"NECROMANCER":"ADVENTURER";
     t.text=title+"  Lv. "+gm.data.level+"   XP "+gm.data.xp+"/"+gm.XpToNext+"   HP "+gm.data.hp+"/"+gm.EffectiveMaxHp+"   MP "+gm.data.mana+"/"+gm.EffectiveMaxMana+"   "+(gm.data.necromancerAwakened?"SHADOWS "+(army?army.army.Count:0):"CLASS NOT AWAKENED")+"   COINS "+gm.data.coins;
    }else if(t.text.StartsWith("DESA ELARION")||t.text.StartsWith("SHADOW VILLAGE")){
     t.text="DESA ELARION  |  SAFE ZONE  •  OPEN WORLD";
    }else if(t.text.StartsWith("WORLD:")){
     var clock=ShadowLordWorldClock.Instance;if(clock)t.text="WORLD: "+clock.TimeLabel+"  •  "+(clock.IsNight?"NIGHT":"DAY")+"  •  "+clock.WeatherLabel;
    }else if(t.text.StartsWith("GUILD:")){
     var guild=FindObjectOfType<ShadowLordGuildManager>();if(guild)t.text="GUILD: "+guild.StatusLine;
    }else if(t.text.StartsWith("AUTO HUNT")){
     t.text="AUTO HUNT: "+(army&&army.autoFarm?"ON":"OFF")+"     SHADOW ARMY     INVENTORY     TRADE";
    }
   }
  }
 }
}