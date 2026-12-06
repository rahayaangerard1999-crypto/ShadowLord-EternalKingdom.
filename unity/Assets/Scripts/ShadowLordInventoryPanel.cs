using UnityEngine;
using UnityEngine.UI;

namespace ShadowLord {
 public sealed class ShadowLordInventoryPanel : MonoBehaviour {
  GameObject panel;
  Text summary;
  Text itemList;
  float refresh;
  void Start(){
   var canvas=GetComponent<Canvas>();if(!canvas)return;
   MakeButton(canvas.transform,"BAG",new Vector2(.215f,.20f),new Vector2(.34f,.28f),Toggle);
   BuildPanel(canvas.transform);
  }
  void BuildPanel(Transform parent){
   panel=new GameObject("Player Inventory Window");panel.transform.SetParent(parent,false);
   var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.34f,.25f);rt.anchorMax=new Vector2(.70f,.77f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var bg=panel.AddComponent<Image>();bg.color=new Color(.025f,.02f,.065f,.96f);
   MakeText(panel.transform,"INVENTORY",new Vector2(.05f,.86f),new Vector2(.95f,.98f),24);
   summary=MakeText(panel.transform,"ITEMS",new Vector2(.06f,.76f),new Vector2(.94f,.85f),15);
   itemList=MakeText(panel.transform,"",new Vector2(.08f,.25f),new Vector2(.92f,.74f),18);itemList.alignment=TextAnchor.UpperLeft;
   MakeButton(panel.transform,"USE HERB (+45 HP)",new Vector2(.08f,.10f),new Vector2(.57f,.20f),UseHerb);
   MakeButton(panel.transform,"CLOSE",new Vector2(.64f,.10f),new Vector2(.92f,.20f),Toggle);
   panel.SetActive(false);
  }
  void Toggle(){if(panel)panel.SetActive(!panel.activeSelf);Refresh();}
  void Update(){if(!panel||!panel.activeSelf)return;refresh+=Time.unscaledDeltaTime;if(refresh<.3f)return;refresh=0;Refresh();}
  void UseHerb(){
   var gm=ShadowLordGameManager.Instance;if(gm==null)return;
   if(gm.data.herbs<=0||gm.data.hp>=gm.data.maxHp)return;
   gm.data.herbs--;gm.data.hp=Mathf.Min(gm.data.maxHp,gm.data.hp+45);gm.Save();Refresh();
  }
  void Refresh(){
   var gm=ShadowLordGameManager.Instance;if(gm==null||summary==null||itemList==null)return;
   summary.text="LEVEL "+gm.data.level+"     COINS "+gm.data.coins;
   itemList.text="ABYSS SIGIL       "+gm.data.abyssSigils+"\n\nHEALING HERB     "+gm.data.herbs+"\n\nSLIME GEL          "+gm.data.slimeGel+"\n\nWOLF FANG        "+gm.data.wolfFang+"\n\nIRON ORE           "+gm.data.ironOre+"\n\n\nAbyss Sigil: dungeon entry key\nHealing Herb: restores 45 HP";
  }
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){
   var go=new GameObject("Inventory Text");go.transform.SetParent(parent,false);
   var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.86f,.68f);t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;return t;
  }
  void MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){
   var go=new GameObject("Inventory Button "+label);go.transform.SetParent(parent,false);
   var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var image=go.AddComponent<Image>();image.color=new Color(.17f,.09f,.29f,.98f);
   var button=go.AddComponent<Button>();button.targetGraphic=image;button.onClick.AddListener(action);
   var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,15);t.color=new Color(1f,.88f,.65f);
  }
 }
}