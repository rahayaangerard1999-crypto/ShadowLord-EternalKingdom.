using UnityEngine;
using UnityEngine.UI;
using UnityEngine.EventSystems;
namespace ShadowLord {
 public sealed class ShadowLordMobileActions:MonoBehaviour {
  public ShadowLordCombat combat;
  void Start(){var canvas=FindObjectOfType<Canvas>();if(!canvas)return;MakeButton(canvas.transform,"ATTACK",new Vector2(.79f,.20f),new Vector2(.97f,.34f),()=>{if(combat)combat.BasicAttack();});MakeButton(canvas.transform,"EXTRACT",new Vector2(.79f,.04f),new Vector2(.97f,.17f),()=>{if(combat)combat.ShadowExtraction();});MakeButton(canvas.transform,"HEAL",new Vector2(.58f,.04f),new Vector2(.76f,.17f),()=>{var gm=ShadowLordGameManager.Instance;if(gm&&gm.data.herbs>0&&gm.data.hp<gm.data.maxHp){gm.data.herbs--;gm.data.hp=Mathf.Min(gm.data.maxHp,gm.data.hp+45);gm.Save();}});}
  void MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){var go=new GameObject(label);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var image=go.AddComponent<Image>();image.color=new Color(.12f,.08f,.20f,.88f);var b=go.AddComponent<Button>();b.targetGraphic=image;b.onClick.AddListener(action);var textGo=new GameObject("Label");textGo.transform.SetParent(go.transform,false);var tr=textGo.AddComponent<RectTransform>();tr.anchorMin=Vector2.zero;tr.anchorMax=Vector2.one;tr.offsetMin=Vector2.zero;tr.offsetMax=Vector2.zero;var t=textGo.AddComponent<Text>();t.text=label;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=22;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.95f,.82f,.55f);}
 }
}