using UnityEngine;
using UnityEngine.UI;

namespace ShadowLord {
 public sealed class ShadowLordArmyPanel : MonoBehaviour {
  ShadowArmyManager army; GameObject panel; Text summary; Text roster; Text farmLabel; Text modeLabel; float refresh;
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
   roster=MakeText(panel.transform,"No shadows recruited",new Vector2(.06f,.38f),new Vector2(.94f,.72f),16);roster.alignment=TextAnchor.UpperLeft;
   modeLabel=MakeText(panel.transform,"FORMATION: HUNT",new Vector2(.05f,.31f),new Vector2(.95f,.37f),14);
   MakeButton(panel.transform,"FOLLOW",new Vector2(.04f,.20f),new Vector2(.34f,.29f),()=>SetFormation(ShadowArmyManager.Formation.Follow));
   MakeButton(panel.transform,"GUARD",new Vector2(.36f,.20f),new Vector2(.64f,.29f),()=>SetFormation(ShadowArmyManager.Formation.Guard));
   MakeButton(panel.transform,"HUNT",new Vector2(.66f,.20f),new Vector2(.96f,.29f),()=>SetFormation(ShadowArmyManager.Formation.Hunt));
   MakeButton(panel.transform,"RECALL",new Vector2(.04f,.06f),new Vector2(.34f,.16f),()=>{if(army)army.RecallAll();});
   farmLabel=MakeText(panel.transform,"AUTO FARM: ON",new Vector2(.36f,.06f),new Vector2(.66f,.16f),12);
   MakeButton(panel.transform,"FARM ON/OFF",new Vector2(.68f,.06f),new Vector2(.96f,.16f),()=>{if(army)army.SetAutoFarm(!army.autoFarm);Refresh();});
   panel.SetActive(false);
  }
  void SetFormation(ShadowArmyManager.Formation value){if(army)army.SetFormation(value);Refresh();}
  void Toggle(){if(panel)panel.SetActive(!panel.activeSelf);Refresh();}
  public void TogglePanel(){Toggle();}
  void Update(){if(!panel||!panel.activeSelf)return;refresh+=Time.unscaledDeltaTime;if(refresh<.35f)return;refresh=0;Refresh();}
  void Refresh(){
   if(!army)army=FindObjectOfType<ShadowArmyManager>();if(!army)return;
   var gm=ShadowLordGameManager.Instance;int capacity=gm?gm.MaxShadowSlots:12;summary.text="RECRUITED  "+army.army.Count+" / "+capacity+"     PATROL  "+army.patrolRadius.ToString("0")+"m";
   farmLabel.text="FARM: "+(army.autoFarm?"ON":"OFF");
   modeLabel.text="FORMATION: "+army.formation.ToString().ToUpperInvariant();
   if(army.army.Count==0){roster.text="No shadows recruited yet.\nDefeat monsters to automatically raise their shadows.";return;}
   var lines="";
   for(int i=0;i<army.army.Count;i++){var s=army.army[i];lines+=(i+1)+". "+(s.bossShadow?"[BOSS] ":"")+"["+army.GetRarityLabel(s)+"] "+s.monsterName+"  Lv."+s.level+"  HP "+Mathf.Max(0,s.hp)+"\n   "+army.GetEvolutionLabel(s)+" | SKILL: "+army.GetShadowSkill(s)+"\n   "+(s.evolutionStage>=2?"MAX EVOLUTION":s.evolutionStage==1?"NEXT: Lv.15 ABYSSAL":"NEXT: Lv.5 AWAKENED")+" | XP "+s.xp+"/"+(s.level*60)+"\n";}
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