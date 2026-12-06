using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordTownNPC:MonoBehaviour {
  public enum Service { Merchant, Blacksmith, Storage }
  public Service service;
  void OnTriggerEnter(Collider other){if(!other.transform.root.CompareTag("Player"))return;var ui=FindObjectOfType<ShadowLordTownServiceUI>();if(ui)ui.ShowPrompt(this);}
  void OnTriggerExit(Collider other){if(!other.transform.root.CompareTag("Player"))return;var ui=FindObjectOfType<ShadowLordTownServiceUI>();if(ui)ui.HidePrompt(this);}
 }
}