using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordWorldManager:MonoBehaviour {
  [System.Serializable] public class Zone {public string name;public int requiredLevel;public Vector3 portal;public int monsterLevel;}
  public Zone[] zones={new Zone{name="Desa Elarion",requiredLevel=1,portal=new Vector3(0,0,0),monsterLevel=1},new Zone{name="Whispering Forest",requiredLevel=1,portal=new Vector3(0,0,49),monsterLevel=5},new Zone{name="Cursed Cemetery",requiredLevel=1,portal=new Vector3(80,0,0),monsterLevel=15},new Zone{name="Abyss Frontier",requiredLevel=1,portal=new Vector3(160,0,0),monsterLevel=25},new Zone{name="Forgotten Kingdom",requiredLevel=1,portal=new Vector3(240,0,0),monsterLevel=40},new Zone{name="Demon Wastes",requiredLevel=1,portal=new Vector3(320,0,0),monsterLevel=55}};
  public bool IsUnlocked(Zone z){return z!=null;}
  public bool Travel(int index){if(index<0||index>=zones.Length)return false;Debug.Log("Open world travel is on foot. Follow the roads to "+zones[index].name+".");return true;}
 }
}