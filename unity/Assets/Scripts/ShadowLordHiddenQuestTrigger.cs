using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordHiddenQuestTrigger:MonoBehaviour {
  public string questId;
  void OnTriggerEnter(Collider other){if(!other.transform.root.CompareTag("Player"))return;var manager=FindObjectOfType<ShadowLordHiddenQuestManager>();if(manager!=null&&manager.Discover(questId)){var hud=FindObjectOfType<ShadowLordHUD>();if(hud)hud.ShowHiddenQuestNotice("HIDDEN QUEST DISCOVERED");}}
 }
}