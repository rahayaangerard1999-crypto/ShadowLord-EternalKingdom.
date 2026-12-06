using System;
using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 [Serializable] public class PlayerSaveData { public string playerName="Necromancer"; public int level=1,xp=0,coins=250; public int hp=100,maxHp=100,mana=100,maxMana=100; public int slimeGel=0,wolfFang=0,ironOre=0,herbs=3,abyssSigils=0; public List<string> completedQuests=new List<string>(); }
 public sealed class ShadowLordGameManager:MonoBehaviour {
  public static ShadowLordGameManager Instance {get;private set;} public PlayerSaveData data=new PlayerSaveData();
  public int XpToNext=>100+data.level*60;
  void Awake(){if(Instance!=null&&Instance!=this){Destroy(gameObject);return;}Instance=this;Load();}
  void Update(){if(data.hp<=0){data.hp=data.maxHp/2;data.mana=data.maxMana/2;data.coins=Mathf.Max(0,data.coins-data.coins/10);var player=GameObject.FindGameObjectWithTag("Player");if(player)player.transform.position=new Vector3(0,0,5);Save();}}
  public void AddXp(int amount){data.xp+=Mathf.Max(0,amount);while(data.xp>=XpToNext){data.xp-=XpToNext;data.level++;data.maxHp+=15;data.hp=data.maxHp;Debug.Log("Level up! "+data.level);}Save();}
  public void AddCoins(int amount){data.coins=Mathf.Max(0,data.coins+amount);Save();}
  public void AddItem(string id,int amount){switch(id){case "slime_gel":data.slimeGel+=amount;break;case "wolf_fang":data.wolfFang+=amount;break;case "iron_ore":data.ironOre+=amount;break;case "healing_herb":data.herbs+=amount;break;case "abyss_sigil":data.abyssSigils+=amount;break;}Save();}
  public bool SpendCoins(int amount){if(amount<0||data.coins<amount)return false;data.coins-=amount;Save();return true;}
  public void Save(){PlayerPrefs.SetString("shadowlord_save",JsonUtility.ToJson(data));PlayerPrefs.Save();}
  public void Load(){var json=PlayerPrefs.GetString("shadowlord_save","");if(!string.IsNullOrEmpty(json)){try{data=JsonUtility.FromJson<PlayerSaveData>(json)??new PlayerSaveData();}catch{data=new PlayerSaveData();}}}
  public void ResetProgress(){data=new PlayerSaveData();Save();}
 }
}