using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordSkillTreePanel:MonoBehaviour {
  GameObject panel; Text status,details;
  void Start(){var canvas=GetComponent<Canvas>();if(!canvas)return;MakeButton(canvas.transform,"SKILLS",new Vector2(.35f,.20f),new Vector2(.48f,.28f),Toggle);Build(canvas.transform);}
  void Build(Transform parent){
   panel=new GameObject("Necromancer Skill Tree");panel.transform.SetParent(parent,false);
   var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.28f,.19f);rt.anchorMax=new Vector2(.73f,.81f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var bg=panel.AddComponent<Image>();bg.color=new Color(.025f,.018f,.07f,.98f);
   MakeText(panel.transform,"NECROMANCER SKILL TREE",new Vector2(.03f,.90f),new Vector2(.97f,.99f),21);
   status=MakeText(panel.transform,"",new Vector2(.04f,.81f),new Vector2(.96f,.89f),16);
   details=MakeText(panel.transform,"",new Vector2(.07f,.46f),new Vector2(.93f,.80f),15);details.alignment=TextAnchor.UpperLeft;
   MakeButton(panel.transform,"DARK MAGIC  +12% SPELL / RANK",new Vector2(.06f,.34f),new Vector2(.94f,.43f),()=>Upgrade("dark"));
   MakeButton(panel.transform,"SOUL MAGIC  -MANA COST / +MAX MP",new Vector2(.06f,.23f),new Vector2(.94f,.32f),()=>Upgrade("soul"));
   MakeButton(panel.transform,"SHADOW SUMMONING  +POWER / +SLOT",new Vector2(.06f,.12f),new Vector2(.94f,.21f),()=>Upgrade("shadow"));
   MakeButton(panel.transform,"CLOSE",new Vector2(.34f,.025f),new Vector2(.66f,.105f),Toggle);
   panel.SetActive(false);Refresh();
  }
  void Toggle(){if(panel)panel.SetActive(!panel.activeSelf);Refresh();}
  void Upgrade(string branch){var gm=ShadowLordGameManager.Instance;if(gm==null)return;if(!gm.SpendSkillPoint(branch))Debug.Log("No skill point available or skill is already max rank.");Refresh();}
  void Refresh(){
   var gm=ShadowLordGameManager.Instance;if(gm==null||status==null||details==null)return;
   status.text="SKILL POINTS: "+gm.data.skillPoints+"   |   MAX RANK: 5";
   details.text="DARK MAGIC  "+gm.data.darkMagicRank+"/5 (UNLOCKED)\nBasic attacks +4% and spells +12% per rank.\n\nSOUL MAGIC  "+gm.data.soulMagicRank+"/5 ("+(gm.IsSkillBranchUnlocked("soul")?"UNLOCKED":"LOCKED: defeat Forest Boss")+")\n+10 maximum MP and lower spell costs per rank.\n\nSHADOW SUMMONING  "+gm.data.shadowSummoningRank+"/5 ("+(gm.IsSkillBranchUnlocked("shadow")?"UNLOCKED":"LOCKED: defeat Skeleton Guardian")+")\nShadow power +10% and army capacity +1 per rank.\n\nEarn skill points by leveling up and completing boss quests.";
  }
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){var go=new GameObject("Skill Tree Text");go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.86f,.68f);t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;return t;}
  void MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){var go=new GameObject("Skill Button "+label);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var image=go.AddComponent<Image>();image.color=new Color(.19f,.08f,.34f,.98f);var b=go.AddComponent<Button>();b.targetGraphic=image;b.onClick.AddListener(action);var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,14);t.color=new Color(1f,.88f,.65f);}
 }
}