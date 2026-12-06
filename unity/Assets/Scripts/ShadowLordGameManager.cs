using System;
using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
 [Serializable] public class ShadowSaveData { public string monsterName=""; public string baseMonsterName=""; public string monsterId=""; public int level=1; public int hp=100; public int maxHp=100; public int xp=0; public bool bossShadow=false; public int rarity=0; public float powerMultiplier=1f; public int evolutionStage=0; public string fusionKind=""; public string variantId=""; public int role=0; }
 [Serializable] public class PlayerSaveData { public string playerName="Adventurer"; public bool necromancerAwakened=false; public string necromancerSpecialization=""; public int level=1,xp=0,coins=0; public int hp=100,maxHp=100,mana=100,maxMana=100; public int slimeGel=0,wolfFang=0,ironOre=0,herbs=0,wood=0,storedSlimeGel=0,storedWolfFang=0,storedIronOre=0,storedHerbs=0,storedWood=0,abyssSigils=0,shadowStaffLoot=0,boneArmorLoot=0,soulRingLoot=0,abyssStaffLoot=0,abyssArmorLoot=0,abyssAmuletLoot=0; public string equippedWeapon=""; public string equippedArmor=""; public string equippedAccessory=""; public int skillPoints=0,darkMagicRank=0,soulMagicRank=0,shadowSummoningRank=0,shadowTankRank=0,shadowAssassinRank=0,shadowBerserkerRank=0,shadowSupportRank=0; public int weaponUpgrade=0,armorUpgrade=0; public List<ShadowSaveData> shadowArmy=new List<ShadowSaveData>(); public bool shadowAutoFarm=false; public int shadowFormation=2; public float shadowPatrolRadius=24f; }
 public sealed class ShadowLordGameManager:MonoBehaviour {
  public static ShadowLordGameManager Instance {get;private set;} public PlayerSaveData data=new PlayerSaveData();
  public int XpToNext=>100+data.level*60;
  public int WeaponDamageBonus=>(data.equippedWeapon=="shadow_staff"?12:data.equippedWeapon=="abyss_staff"?25:0)+data.weaponUpgrade*5;
  public int ArmorReduction=>(data.equippedArmor=="bone_armor"?3:data.equippedArmor=="abyss_armor"?7:0)+data.armorUpgrade*2;
  public int AccessoryHpBonus=>data.equippedAccessory=="soul_ring"?30:data.equippedAccessory=="abyss_amulet"?60:0;
  public int AccessoryManaBonus=>data.equippedAccessory=="soul_ring"?25:data.equippedAccessory=="abyss_amulet"?50:0;
  public int EffectiveMaxHp=>data.maxHp+AccessoryHpBonus; public int EffectiveMaxMana=>data.maxMana+AccessoryManaBonus+data.soulMagicRank*10;
  public float DarkMagicMultiplier=>1f+data.darkMagicRank*.12f; public int SoulBoltCost=>Mathf.Max(5,15-data.soulMagicRank*2); public int DarkNovaCost=>Mathf.Max(12,35-data.soulMagicRank*3); public int MaxShadowSlots=>12+data.shadowSummoningRank; public float ShadowPowerMultiplier=>1f+data.shadowSummoningRank*.10f;
  void Awake(){if(Instance!=null&&Instance!=this){Destroy(gameObject);return;}Instance=this;Load();}
  void Update(){if(data.hp<=0){data.hp=data.maxHp/2;data.mana=data.maxMana/2;data.coins=Mathf.Max(0,data.coins-data.coins/10);var player=GameObject.FindGameObjectWithTag("Player");if(player)player.transform.position=new Vector3(0,0,5);Save();}}
  public bool IsNecromancerAwakened=>data!=null&&data.necromancerAwakened;
  public void AddXp(int amount){data.xp+=Mathf.Max(0,amount);while(data.xp>=XpToNext){data.xp-=XpToNext;data.level++;data.skillPoints++;data.maxHp+=15;data.hp=data.maxHp;Debug.Log("Level up! "+data.level+" | Skill point +1");}Save();}
  public void AddCoins(int amount){data.coins=Mathf.Max(0,data.coins+amount);Save();}
  public void AddItem(string id,int amount){switch(id){case "slime_gel":data.slimeGel+=amount;break;case "wolf_fang":data.wolfFang+=amount;break;case "iron_ore":data.ironOre+=amount;break;case "healing_herb":data.herbs+=amount;break;case "wood":data.wood+=amount;break;case "abyss_sigil":data.abyssSigils+=amount;break;case "shadow_staff":data.shadowStaffLoot+=amount;break;case "bone_armor":data.boneArmorLoot+=amount;break;case "soul_ring":data.soulRingLoot+=amount;break;case "abyss_staff":data.abyssStaffLoot+=amount;break;case "abyss_armor":data.abyssArmorLoot+=amount;break;case "abyss_amulet":data.abyssAmuletLoot+=amount;break;}Save();}
  public bool IsSkillBranchUnlocked(string branch){if(!data.necromancerAwakened)return false;if(branch=="dark")return true;if(branch=="soul")return data.level>=20;if(branch=="shadow")return data.level>=30;return false;}
  public void AddSkillPoints(int amount){data.skillPoints=Mathf.Max(0,data.skillPoints+amount);Save();}
  public bool SpendSkillPoint(string branch){if(data.skillPoints<=0||!IsSkillBranchUnlocked(branch))return false;if(branch=="dark"&&data.darkMagicRank<5)data.darkMagicRank++;else if(branch=="soul"&&data.soulMagicRank<5){data.soulMagicRank++;data.mana=Mathf.Min(EffectiveMaxMana,data.mana+10);}else if(branch=="shadow"&&data.shadowSummoningRank<5)data.shadowSummoningRank++;else return false;data.skillPoints--;Save();return true;}
  public int GetShadowRoleRank(string role){switch(role){case "Tank":return data.shadowTankRank;case "Assassin":return data.shadowAssassinRank;case "Berserker":return data.shadowBerserkerRank;case "Support":return data.shadowSupportRank;default:return 0;}}
  public bool SpendShadowRolePoint(string role){if(data.skillPoints<=0)return false;int required=role=="Tank"?20:role=="Assassin"?25:role=="Berserker"?30:role=="Support"?35:999;if(data.level<required)return false;int rank=GetShadowRoleRank(role);if(rank>=3)return false;switch(role){case "Tank":data.shadowTankRank++;break;case "Assassin":data.shadowAssassinRank++;break;case "Berserker":data.shadowBerserkerRank++;break;case "Support":data.shadowSupportRank++;break;default:return false;}data.skillPoints--;Save();return true;}
  public bool EquipItem(string slot,string id){if(slot=="weapon"&&(id=="shadow_staff"||id=="abyss_staff"))data.equippedWeapon=id;else if(slot=="armor"&&(id=="bone_armor"||id=="abyss_armor"))data.equippedArmor=id;else if(slot=="accessory"&&(id=="soul_ring"||id=="abyss_amulet"))data.equippedAccessory=id;else return false;Save();return true;}
  public bool SellLoot(string id,int amount){
   if(amount<=0)return false;int owned=0,price=0;
   switch(id){case "slime_gel":owned=data.slimeGel;price=4;break;case "wolf_fang":owned=data.wolfFang;price=12;break;case "iron_ore":owned=data.ironOre;price=18;break;case "healing_herb":owned=data.herbs;price=8;break;case "wood":owned=data.wood;price=5;break;case "abyss_sigil":owned=data.abyssSigils;price=150;break;case "shadow_staff":owned=data.shadowStaffLoot;price=60;break;case "bone_armor":owned=data.boneArmorLoot;price=70;break;case "soul_ring":owned=data.soulRingLoot;price=90;break;case "abyss_staff":owned=data.abyssStaffLoot;price=300;break;case "abyss_armor":owned=data.abyssArmorLoot;price=320;break;case "abyss_amulet":owned=data.abyssAmuletLoot;price=350;break;default:return false;}
   if(owned<amount)return false;
   switch(id){case "slime_gel":data.slimeGel-=amount;break;case "wolf_fang":data.wolfFang-=amount;break;case "iron_ore":data.ironOre-=amount;break;case "healing_herb":data.herbs-=amount;break;case "wood":data.wood-=amount;break;case "abyss_sigil":data.abyssSigils-=amount;break;case "shadow_staff":data.shadowStaffLoot-=amount;break;case "bone_armor":data.boneArmorLoot-=amount;break;case "soul_ring":data.soulRingLoot-=amount;break;case "abyss_staff":data.abyssStaffLoot-=amount;break;case "abyss_armor":data.abyssArmorLoot-=amount;break;case "abyss_amulet":data.abyssAmuletLoot-=amount;break;}
   data.coins+=price*amount;Save();return true;
  }
  public bool SellAllLoot(string id){
   int amount=0;switch(id){
    case "slime_gel":amount=data.slimeGel;break;case "wolf_fang":amount=data.wolfFang;break;case "iron_ore":amount=data.ironOre;break;case "healing_herb":amount=data.herbs;break;case "wood":amount=data.wood;break;case "abyss_sigil":amount=data.abyssSigils;break;
    case "shadow_staff":amount=data.shadowStaffLoot;break;case "bone_armor":amount=data.boneArmorLoot;break;case "soul_ring":amount=data.soulRingLoot;break;case "abyss_staff":amount=data.abyssStaffLoot;break;case "abyss_armor":amount=data.abyssArmorLoot;break;case "abyss_amulet":amount=data.abyssAmuletLoot;break;
   }
   return amount>0&&SellLoot(id,amount);
  }
  public bool EquipLoot(string slot,string id){
   if(slot=="weapon"&&id=="shadow_staff"&&data.shadowStaffLoot>0){data.shadowStaffLoot--;data.equippedWeapon=id;}
   else if(slot=="weapon"&&id=="abyss_staff"&&data.abyssStaffLoot>0){data.abyssStaffLoot--;data.equippedWeapon=id;}
   else if(slot=="armor"&&id=="bone_armor"&&data.boneArmorLoot>0){data.boneArmorLoot--;data.equippedArmor=id;}
   else if(slot=="armor"&&id=="abyss_armor"&&data.abyssArmorLoot>0){data.abyssArmorLoot--;data.equippedArmor=id;}
   else if(slot=="accessory"&&id=="soul_ring"&&data.soulRingLoot>0){data.soulRingLoot--;data.equippedAccessory=id;}
   else if(slot=="accessory"&&id=="abyss_amulet"&&data.abyssAmuletLoot>0){data.abyssAmuletLoot--;data.equippedAccessory=id;}
   else return false;Save();return true;
  }
  public bool UpgradeEquipped(string slot){int rank=slot=="weapon"?data.weaponUpgrade:slot=="armor"?data.armorUpgrade:-1;if(rank<0||rank>=5)return false;if(slot=="weapon"&&string.IsNullOrEmpty(data.equippedWeapon))return false;if(slot=="armor"&&string.IsNullOrEmpty(data.equippedArmor))return false;int oreCost=2+rank,coinCost=100*(rank+1);if(data.ironOre<oreCost||data.coins<coinCost)return false;data.ironOre-=oreCost;data.coins-=coinCost;if(slot=="weapon")data.weaponUpgrade++;else data.armorUpgrade++;Save();return true;}

  public bool MoveToStorage(string id,int amount,bool deposit){if(amount<=0)return false;int carried=0,stored=0;switch(id){case "slime_gel":carried=data.slimeGel;stored=data.storedSlimeGel;break;case "wolf_fang":carried=data.wolfFang;stored=data.storedWolfFang;break;case "iron_ore":carried=data.ironOre;stored=data.storedIronOre;break;case "healing_herb":carried=data.herbs;stored=data.storedHerbs;break;case "wood":carried=data.wood;stored=data.storedWood;break;default:return false;}if(deposit){if(carried<amount)return false;carried-=amount;stored+=amount;}else{if(stored<amount)return false;stored-=amount;carried+=amount;}switch(id){case "slime_gel":data.slimeGel=carried;data.storedSlimeGel=stored;break;case "wolf_fang":data.wolfFang=carried;data.storedWolfFang=stored;break;case "iron_ore":data.ironOre=carried;data.storedIronOre=stored;break;case "healing_herb":data.herbs=carried;data.storedHerbs=stored;break;case "wood":data.wood=carried;data.storedWood=stored;break;}Save();return true;}
  public bool SpendCoins(int amount){if(amount<0||data.coins<amount)return false;data.coins-=amount;Save();return true;}
  public void Save(){PlayerPrefs.SetString("shadowlord_save",JsonUtility.ToJson(data));PlayerPrefs.Save();}
  public void Load(){var json=PlayerPrefs.GetString("shadowlord_save","");if(!string.IsNullOrEmpty(json)){try{data=JsonUtility.FromJson<PlayerSaveData>(json)??new PlayerSaveData();}catch{data=new PlayerSaveData();}}}
  public void ResetProgress(){data=new PlayerSaveData();Save();}
 }
}