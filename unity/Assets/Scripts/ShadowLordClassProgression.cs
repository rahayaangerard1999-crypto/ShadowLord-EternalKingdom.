using UnityEngine;
using UnityEngine.UI;
using System.Collections.Generic;

namespace ShadowLord {
 public sealed class ShadowLordClassProgression:MonoBehaviour {
  static readonly string[] Specializations={"Shadow Monarch","Soul Reaper","Bone Commander","Plague Necromancer","Blood Necromancer","Wraith Caller"};
  Canvas canvas;
  Text status;
  GameObject awakenButton;
  readonly List<GameObject> specializationButtons=new List<GameObject>();
  float refresh;
  void Start(){canvas=FindObjectOfType<Canvas>();BuildPanel();}
  public bool CanAwaken(){var gm=ShadowLordGameManager.Instance;return gm!=null&&!gm.data.necromancerAwakened&&gm.data.level>=10&&gm.data.completedQuests.Contains("first_hunt");}
  public bool AwakenNecromancer(){
   var gm=ShadowLordGameManager.Instance;if(!CanAwaken())return false;
   gm.data.necromancerAwakened=true;gm.data.playerName="Necromancer";gm.data.necromancerSpecialization="";gm.Save();
   Debug.Log("CLASS AWAKENED: Necromancer");return true;
  }
  public bool ChooseSpecialization(string specialization){
   var gm=ShadowLordGameManager.Instance;if(gm==null||!gm.data.necromancerAwakened||gm.data.level<20)return false;
   bool valid=false;foreach(var option in Specializations)if(option==specialization)valid=true;
   if(!valid)return false;gm.data.necromancerSpecialization=specialization;gm.Save();
   Debug.Log("NECROMANCER SPECIALIZATION: "+specialization);return true;
  }
  public bool IsSpecializationUnlocked(string specialization){var gm=ShadowLordGameManager.Instance;return gm!=null&&gm.data.necromancerAwakened&&gm.data.level>=20&&gm.data.necromancerSpecialization==specialization;}
  void Update(){refresh+=Time.deltaTime;if(refresh<.5f)return;refresh=0;RefreshStatus();}
  void BuildPanel(){
   if(!canvas)return;
   var panel=new GameObject("Class Awakening Panel");panel.transform.SetParent(canvas.transform,false);
   var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.02f,.34f);rt.anchorMax=new Vector2(.34f,.56f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var bg=panel.AddComponent<Image>();bg.color=new Color(.035f,.025f,.07f,.92f);
   status=MakeText(panel.transform,"CLASS: ADVENTURER",new Vector2(0,.72f),new Vector2(1,1),19);
   awakenButton=MakeButton(panel.transform,"AWAKEN NECROMANCER",new Vector2(.04f,.49f),new Vector2(.96f,.70f),()=>{AwakenNecromancer();RefreshStatus();});
   string[] labels={"SHADOW MONARCH","SOUL REAPER","BONE COMMANDER","PLAGUE NECROMANCER","BLOOD NECROMANCER","WRAITH CALLER"};
   for(int i=0;i<Specializations.Length;i++){string selected=Specializations[i];float top=.46f-i*.075f;specializationButtons.Add(MakeButton(panel.transform,labels[i],new Vector2(.04f,top-.065f),new Vector2(.96f,top),()=>{ChooseSpecialization(selected);RefreshStatus();}));}
   RefreshStatus();
  }
  void RefreshStatus(){
   var gm=ShadowLordGameManager.Instance;if(!status||gm==null)return;
   if(awakenButton)awakenButton.SetActive(CanAwaken());\n   bool canChoose=gm.data.necromancerAwakened&&gm.data.level>=20&&string.IsNullOrEmpty(gm.data.necromancerSpecialization);\n   foreach(var button in specializationButtons)if(button)button.SetActive(canChoose);\n   if(!gm.data.necromancerAwakened)status.text=gm.data.level<10?"CLASS: ADVENTURER | AWAKEN AT LV.10":"CLASS: ADVENTURER | COMPLETE FIRST HUNT";
   else if(gm.data.level<20)status.text="CLASS: NECROMANCER | SPECIALIZATION AT LV.20";
   else status.text=string.IsNullOrEmpty(gm.data.necromancerSpecialization)?"NECROMANCER | CHOOSE SPECIALIZATION":"NECROMANCER | "+gm.data.necromancerSpecialization.ToUpperInvariant();
  }
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){var go=new GameObject("Class Status");go.transform.SetParent(parent,false);var r=go.AddComponent<RectTransform>();r.anchorMin=min;r.anchorMax=max;r.offsetMin=Vector2.zero;r.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.84f,.61f);return t;}
  GameObject MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){var go=new GameObject(label);go.transform.SetParent(parent,false);var r=go.AddComponent<RectTransform>();r.anchorMin=min;r.anchorMax=max;r.offsetMin=Vector2.zero;r.offsetMax=Vector2.zero;var image=go.AddComponent<Image>();image.color=new Color(.16f,.09f,.25f,.96f);var b=go.AddComponent<Button>();b.targetGraphic=image;b.onClick.AddListener(action);var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,13);t.color=Color.white;return go;}
 }
}