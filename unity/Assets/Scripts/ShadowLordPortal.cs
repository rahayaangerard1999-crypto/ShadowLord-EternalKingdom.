using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordPortal:MonoBehaviour {
  public int destinationIndex;bool ready=true;
  void OnTriggerEnter(Collider other){if(!ready||!other.CompareTag("Player"))return;var world=FindObjectOfType<ShadowLordWorldManager>();if(world&&world.Travel(destinationIndex)){ready=false;Invoke(nameof(ResetGate),2f);}}
  void ResetGate(){ready=true;}
 }
}