using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordWorldManager:MonoBehaviour {
  [System.Serializable] public class Zone {public string name;public int requiredLevel;public string requiredQuest;public Vector3 portal;public int monsterLevel;}
  public Zone[] zones={new Zone{name="Shadow Village",requiredLevel=1,portal=new Vector3(0,0,0),monsterLevel=1},new Zone{name="Whispering Forest",requiredLevel=10,requiredQuest="first_hunt",portal=new Vector3(0,0,49),monsterLevel=10},new Zone{name="Cursed Cemetery",requiredLevel=20,requiredQuest="forest_boss",portal=new Vector3(80,0,0),monsterLevel=20},new Zone{name="Abyss Dungeon",requiredLevel=30,requiredQuest="cemetery_guardian",portal=new Vector3(160,0,0),monsterLevel=30},new Zone{name="Forgotten Kingdom",requiredLevel=45,requiredQuest="abyss_seal",portal=new Vector3(240,0,0),monsterLevel=45},new Zone{name="Demon Realm",requiredLevel=60,requiredQuest="kingdom_fall",portal=new Vector3(320,0,0),monsterLevel=60}};
  public bool IsUnlocked(Zone z){var gm=ShadowLordGameManager.Instance;if(gm==null||gm.data.level<z.requiredLevel)return false;return string.IsNullOrEmpty(z.requiredQuest)||gm.data.completedQuests.Contains(z.requiredQuest);}
  public bool Travel(int index){if(index<0||index>=zones.Length||!IsUnlocked(zones[index]))return false;var p=GameObject.FindGameObjectWithTag("Player");if(p)p.transform.position=zones[index].portal+Vector3.forward*3;return true;}
 }
}