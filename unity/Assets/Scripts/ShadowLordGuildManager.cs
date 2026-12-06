using System;
using UnityEngine;
namespace ShadowLord {
 [Serializable] public class GuildSaveData {
  public string guildName=""; public int guildLevel=1,guildXp=0,contribution=0,questKills=0,bossWins=0; public bool guildQuestClaimed=false;
 }
 public sealed class ShadowLordGuildManager:MonoBehaviour {
  public static ShadowLordGuildManager Instance {get;private set;}
  public GuildSaveData data=new GuildSaveData();
  ShadowLordMonsterSpawner bossSpawner; ShadowLordMonster activeBoss;
  public bool HasGuild=>!string.IsNullOrEmpty(data.guildName);
  public int XpToNext=>data.guildLevel*500;
  public string StatusLine=>!HasGuild?"No Guild":data.guildName+"  Lv."+data.guildLevel+"  EXP "+data.guildXp+"/"+XpToNext;
  void Awake(){if(Instance!=null&&Instance!=this){Destroy(gameObject);return;}Instance=this;Load();}
  void Start(){var territory=FindObjectOfType<ShadowLordGuildTerritory>();if(territory)territory.SetOwned(!string.IsNullOrEmpty(data.territoryName));var go=new GameObject("Guild Boss Spawner");go.transform.position=new Vector3(24,0,-29);bossSpawner=go.AddComponent<ShadowLordMonsterSpawner>();bossSpawner.manualWaves=true;bossSpawner.zoneLevel=25;}
  public bool CreateGuild(string name){name=(name??"").Trim();if(HasGuild||name.Length<3||name.Length>20)return false;data.guildName=name;Save();return true;}
  public bool Donate(int coins){var gm=ShadowLordGameManager.Instance;if(!HasGuild||gm==null||coins<50||coins%50!=0||!gm.SpendCoins(coins))return false;data.contribution+=coins;if(data.members!=null&&data.members.Count>0){var member=data.members[0];member.contribution+=coins;member.rank=member.contribution>=1000?"Officer":member.contribution>=300?"Veteran":"Member";}AddGuildXp(coins/2);Save();return true;}
  public void AddGuildXp(int amount){if(!HasGuild||amount<=0)return;data.guildXp+=amount;while(data.guildXp>=XpToNext){data.guildXp-=XpToNext;data.guildLevel++;Debug.Log("Guild level up: "+data.guildLevel);}Save();}
  public void OnMonsterKilled(string id){if(!HasGuild)return;if(id=="guild_guardian"&&activeBoss!=null){activeBoss=null;data.bossWins++;AddGuildXp(500);var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.AddXp(1200);gm.AddCoins(800);gm.AddItem("abyss_sigil",1);}Save();return;}if(data.guildQuestClaimed)return;data.questKills++;if(data.questKills>=10){data.guildQuestClaimed=true;AddGuildXp(300);var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.AddCoins(300);gm.AddItem("iron_ore",5);}Debug.Log("Guild Quest completed: Monster Patrol");}Save();}
  public bool StartGuildBoss(){if(!HasGuild||activeBoss!=null||data.guildLevel<2||bossSpawner==null)return false;activeBoss=bossSpawner.Spawn("guild_guardian");if(activeBoss==null)return false;activeBoss.displayName="Guild Warden";activeBoss.SetCurrentHealth(8000+data.guildLevel*1000);activeBoss.xpReward=1200;activeBoss.coinReward=800;activeBoss.transform.position=new Vector3(24,0,-29);return true;}
  public bool ClaimQuest(){return false;}
  void Save(){PlayerPrefs.SetString("shadowlord_guild_save",JsonUtility.ToJson(data));PlayerPrefs.Save();}
  void Load(){string json=PlayerPrefs.GetString("shadowlord_guild_save","");if(string.IsNullOrEmpty(json))return;try{data=JsonUtility.FromJson<GuildSaveData>(json)??new GuildSaveData();}catch{data=new GuildSaveData();}}
 }
}