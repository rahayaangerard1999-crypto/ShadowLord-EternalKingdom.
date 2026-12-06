using System;
using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 [Serializable] public class GuildMemberData { public string memberName=""; public string role="Warrior"; public string rank="Member"; public int level=1,contribution=0; }
 [Serializable] public class GuildSaveData {
  public string guildName=""; public int guildLevel=1,guildXp=0,contribution=0,questKills=0,bossWins=0;
  public bool guildQuestClaimed=false; public List<GuildMemberData> members=new List<GuildMemberData>();
  public string territoryName=""; public int warsWon=0,warsLost=0,warMedals=0; public string lastWarResult="No war fought";
 }
 public sealed class ShadowLordGuildManager:MonoBehaviour {
  public static ShadowLordGuildManager Instance {get;private set;}
  public GuildSaveData data=new GuildSaveData();
  ShadowLordMonsterSpawner bossSpawner; ShadowLordMonster activeBoss;
  readonly string[] recruitNames={"Alden","Mira","Thorne","Selene","Darius"};
  readonly string[] recruitRoles={"Knight","Ranger","Mage","Cleric","Berserker"};
  public bool HasGuild=>!string.IsNullOrEmpty(data.guildName);
  public int XpToNext=>data.guildLevel*500;
  public int MemberLimit=>Mathf.Min(10,3+data.guildLevel);
  public string StatusLine=>!HasGuild?"No Guild":data.guildName+"  Lv."+data.guildLevel+"  EXP "+data.guildXp+"/"+XpToNext;
  public string MemberSummary=>data.members.Count+"/"+MemberLimit+" members";
  public string TerritorySummary=>string.IsNullOrEmpty(data.territoryName)?"No territory owned":"Territory: "+data.territoryName;
  void Awake(){if(Instance!=null&&Instance!=this){Destroy(gameObject);return;}Instance=this;Load();}
  void Start(){var go=new GameObject("Guild Boss Spawner");go.transform.position=new Vector3(24,0,-29);bossSpawner=go.AddComponent<ShadowLordMonsterSpawner>();bossSpawner.manualWaves=true;bossSpawner.zoneLevel=25;}
  public bool CreateGuild(string name){name=(name??"").Trim();if(HasGuild||name.Length<3||name.Length>20)return false;data.guildName=name;Save();return true;}
  public bool Donate(int coins){var gm=ShadowLordGameManager.Instance;if(!HasGuild||gm==null||coins<50||coins%50!=0||!gm.SpendCoins(coins))return false;data.contribution+=coins;if(data.members.Count>0){var member=data.members[0];member.contribution+=coins;member.rank=member.contribution>=1000?"Officer":member.contribution>=300?"Veteran":"Member";}AddGuildXp(coins/2);Save();return true;}
  public void AddGuildXp(int amount){if(!HasGuild||amount<=0)return;data.guildXp+=amount;while(data.guildXp>=XpToNext){data.guildXp-=XpToNext;data.guildLevel++;Debug.Log("Guild level up: "+data.guildLevel);}Save();}
  public bool RecruitMember(){if(!HasGuild||data.members.Count>=MemberLimit)return false;var gm=ShadowLordGameManager.Instance;if(gm==null||!gm.SpendCoins(100))return false;int index=data.members.Count;data.members.Add(new GuildMemberData{memberName=recruitNames[index%recruitNames.Length],role=recruitRoles[index%recruitRoles.Length],rank="Member",level=Mathf.Max(1,data.guildLevel)});Save();return true;}
  public bool PromoteMember(int index){if(!HasGuild||index<0||index>=data.members.Count)return false;var m=data.members[index];if(m.rank=="Officer"||m.rank=="Vice Leader")return false;if(m.contribution>=1000)m.rank="Officer";else if(m.contribution>=300)m.rank="Veteran";else return false;Save();return true;}
  public void OnMonsterKilled(string id){if(!HasGuild)return;if(id=="guild_guardian"&&activeBoss!=null){activeBoss=null;data.bossWins++;AddGuildXp(500);var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.AddXp(1200);gm.AddCoins(800);gm.AddItem("abyss_sigil",1);}Save();return;}if(data.guildQuestClaimed)return;data.questKills++;if(data.questKills>=10){data.guildQuestClaimed=true;AddGuildXp(300);var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.AddCoins(300);gm.AddItem("iron_ore",5);}Debug.Log("Guild Quest completed: Monster Patrol");}Save();}
  public bool StartGuildBoss(){if(!HasGuild||activeBoss!=null||data.guildLevel<2||bossSpawner==null)return false;activeBoss=bossSpawner.Spawn("guild_guardian");if(activeBoss==null)return false;activeBoss.displayName="Guild Warden";activeBoss.SetCurrentHealth(8000+data.guildLevel*1000);activeBoss.xpReward=1200;activeBoss.coinReward=800;activeBoss.transform.position=new Vector3(24,0,-29);return true;}
  public bool StartGuildWar(){if(!HasGuild||data.guildLevel<2||data.members.Count<2)return false;int ownPower=data.guildLevel*100;foreach(var m in data.members)ownPower+=m.level*35+(m.rank=="Veteran"?25:m.rank=="Officer"?50:0);int enemyPower=UnityEngine.Random.Range(ownPower-100,ownPower+151);bool win=ownPower>=enemyPower;data.lastWarResult=win?"VICTORY - "+enemyPower+" enemy power defeated":"DEFEAT - rival power "+enemyPower;if(win){data.warsWon++;data.warMedals++;data.territoryName="Ashen Frontier";var territory=FindObjectOfType<ShadowLordGuildTerritory>();if(territory)territory.SetOwned(true);AddGuildXp(750);var gm=ShadowLordGameManager.Instance;if(gm!=null){gm.AddCoins(600);gm.AddItem("iron_ore",8);}}else data.warsLost++;Save();return true;}
  void Save(){if(data.members==null)data.members=new List<GuildMemberData>();PlayerPrefs.SetString("shadowlord_guild_save",JsonUtility.ToJson(data));PlayerPrefs.Save();}
  void Load(){string json=PlayerPrefs.GetString("shadowlord_guild_save","");if(string.IsNullOrEmpty(json))return;try{data=JsonUtility.FromJson<GuildSaveData>(json)??new GuildSaveData();}catch{data=new GuildSaveData();}if(data.members==null)data.members=new List<GuildMemberData>();}
 }
}