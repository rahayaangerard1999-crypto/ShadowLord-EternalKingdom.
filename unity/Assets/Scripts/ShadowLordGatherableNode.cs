using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordGatherableNode:MonoBehaviour {
  public static ShadowLordGatherableNode Current {get;private set;}
  public string itemId="wood";public int yieldAmount=2;public float respawnSeconds=20f;
  float availableAt;bool depleted;
  Renderer[] visuals;
  void Awake(){visuals=GetComponentsInChildren<Renderer>();}
  void OnTriggerEnter(Collider other){if(other.transform.root.CompareTag("Player"))Current=this;}
  void OnTriggerStay(Collider other){if(other.transform.root.CompareTag("Player"))Current=this;}
  void OnTriggerExit(Collider other){if(other.transform.root.CompareTag("Player")&&Current==this)Current=null;}
  void Update(){if(depleted&&Time.time>=availableAt){depleted=false;foreach(var r in visuals)if(r)r.enabled=true;}}
  public bool Gather(){if(depleted||Time.time<availableAt)return false;var gm=ShadowLordGameManager.Instance;if(!gm)return false;gm.AddItem(itemId,yieldAmount);depleted=true;availableAt=Time.time+respawnSeconds;foreach(var r in visuals)if(r)r.enabled=false;Debug.Log("Gathered "+yieldAmount+" "+itemId);return true;}
 }
}
