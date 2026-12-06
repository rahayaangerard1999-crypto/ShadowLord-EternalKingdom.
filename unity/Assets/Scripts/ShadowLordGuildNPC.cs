using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordGuildNPC:MonoBehaviour {
  void OnTriggerEnter(Collider other){if(!other.transform.root.CompareTag("Player"))return;var ui=FindObjectOfType<ShadowLordGuildUI>();if(ui)ui.ShowPrompt();}
  void OnTriggerExit(Collider other){if(!other.transform.root.CompareTag("Player"))return;var ui=FindObjectOfType<ShadowLordGuildUI>();if(ui)ui.HidePrompt();}
 }
}