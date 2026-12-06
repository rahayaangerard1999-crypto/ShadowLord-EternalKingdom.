using UnityEngine;
using UnityEngine.UI;

namespace ShadowLord {
 public sealed class ShadowLordArmyPanel : MonoBehaviour {
  ShadowArmyManager army; GameObject panel; Text summary; Text roster; Text farmLabel; float refresh;
  void Start(){
   army=FindObjectOfType<ShadowArmyManager>();
   var canvas=GetComponent<Canvas>();if(!canvas)return;
   MakeButton(canvas.transform,"SHADOWS",new Vector2(.02f,.20f),new Vector2(.20f,.28f),()=>Toggle());
   BuildPanel(canvas.transform);
  }
  void BuildPanel(Transform parent){
   panel=new GameObject("Shadow Army Window");panel.transform.SetParent(parent,false);
   var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.025f,.31f);rt.anchorMax=new Vector2(.34f,.76f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var bg=panel.AddComponent<Image>();bg.color=new Color(.035f,.025f,.075f,.94f);
   MakeText(panel.transform,"SHADOW ARMY",new Vector2(.04f,.84f),new Vector2(.96f,.98f),23);
   summary=MakeText(panel.transform,"0 / 12 shadows",new Vector2(.05f,.73f),new Vector2(.95f,.84f),17);
   roster=MakeText(panel.transform,"No shadows recruited",new Vector2(.06f,.30f),new Vector2(.94f,.72f),16);roster.alignment=TextAnchor.UpperLeft;
   MakeButton(panel.transform,"RECALL ALL",new Vector2(.05f,.16f),new Vector2(.48f,.27f),()=>{if(army)army.RecallAll();});
   farmLabel=MakeText(panel.transform,"AUTO FARM: ON",new Vector2(.52f,.16f),new Vector2(.95f,.27f),15);
   MakeButton(panel.transform,"TOGGLE FARM",new Vector2(.05f,.03f),new Vector2(.48f,.14f),()=>{if(army)army.SetAutoFarm(!army.autoFarm);Refresh();});
   MakeButton(panel.transform,"CLOSE",new Vector2(.52f,.03f),new Vector2(.95f,.14f),()=>panel.SetActive(false));
   panel.SetActive(false);
  }
  void Toggle(){if(panel)panel.SetActive(!panel.activeSelf);Refresh();}
  void Update(){if(!panel||!panel.activeSelf)return;refresh+=Time.unscaledDeltaTime;if(refresh<.35f)return;refresh=0;Refresh();}
  void Refresh(){
   if(!army)army=FindObjectOfType<ShadowArmyManager>();if(!army)return;
   summary.text="RECRUITED  "+army.army.Count+" / 12     PATROL  "+army.patrolRadius.ToString("0")+"m";
   farmLabel.text="AUTO FARM: "+(army.autoFarm?"ON":"OFF");
   if(army.army.Count==0){roster.text="No shadows recruited yet.\nDefeat a monster, then use EXTRACT.";return;}
   var lines="";
   for(int i=0;i<army.army.Count;i++){var s=army.army[i];lines+=(i+1)+". "+s.monsterName+"  Lv."+s.level+"  HP "+Mathf.Max(0,s.hp)+"\n";}
   roster.text=lines;
  }
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){
   var go=new GameObject("Text "+value);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.94f,.84f,.65f);t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;return t;
  }
  void MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){
   var go=new GameObject("Button "+label);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var image=go.AddComponent<Image>();image.color=new Color(.16f,.09f,.27f,.96f);var button=go.AddComponent<Button>();button.targetGraphic=image;button.onClick.AddListener(action);
   var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,15);t.color=new Color(1f,.87f,.62f);
  }
 }
}