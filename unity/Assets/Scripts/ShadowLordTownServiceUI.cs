using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordTownServiceUI:MonoBehaviour {
  GameObject prompt,panel,merchantGroup,smithGroup;Text title,status;ShadowLordTownNPC current;float refresh;
  void Start(){Build();}
  void Build(){
   var canvas=GetComponent<Canvas>();if(!canvas)return;
   prompt=new GameObject("Town NPC Interaction Prompt");prompt.transform.SetParent(canvas.transform,false);var pr=prompt.AddComponent<RectTransform>();pr.anchorMin=new Vector2(.36f,.08f);pr.anchorMax=new Vector2(.64f,.17f);pr.offsetMin=Vector2.zero;pr.offsetMax=Vector2.zero;var pi=prompt.AddComponent<Image>();pi.color=new Color(.035f,.025f,.075f,.96f);MakeButton(prompt.transform,"TALK TO NPC",Vector2.zero,Vector2.one,Talk);
   panel=new GameObject("Town Trade and Forge Window");panel.transform.SetParent(canvas.transform,false);var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.25f,.18f);rt.anchorMax=new Vector2(.75f,.84f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var bg=panel.AddComponent<Image>();bg.color=new Color(.025f,.02f,.065f,.98f);
   title=MakeText(panel.transform,"",new Vector2(.04f,.88f),new Vector2(.96f,.98f),21);
   status=MakeText(panel.transform,"",new Vector2(.05f,.73f),new Vector2(.95f,.86f),14);
   merchantGroup=MakeGroup("Merchant Trade");smithGroup=MakeGroup("Blacksmith Forge");
   string[] ids={"slime_gel","wolf_fang","iron_ore","healing_herb","wood","abyss_sigil","shadow_staff","bone_armor","soul_ring","abyss_staff","abyss_armor","abyss_amulet"};
   string[] labels={"SELL ALL SLIME GEL","SELL ALL WOLF FANGS","SELL ALL IRON ORE","SELL ALL HERBS","SELL ALL WOOD","SELL ALL ABYSS SIGILS","SELL ALL SHADOW STAFFS","SELL ALL BONE ARMOR","SELL ALL SOUL RINGS","SELL ALL ABYSS STAFFS","SELL ALL ABYSS ARMOR","SELL ALL ABYSS AMULETS"};
   for(int i=0;i<ids.Length;i++){string id=ids[i];int row=i%6;int col=i/6;float top=.96f-row*.155f;float left=col==0?.04f:.52f;float right=col==0?.48f:.96f;MakeButton(merchantGroup.transform,labels[i],new Vector2(left,top-.14f),new Vector2(right,top),()=>Sell(id));}
   MakeButton(smithGroup.transform,"UPGRADE WEAPON",new Vector2(.08f,.58f),new Vector2(.92f,.78f),()=>Upgrade("weapon"));
   MakeButton(smithGroup.transform,"UPGRADE ARMOR",new Vector2(.08f,.34f),new Vector2(.92f,.54f),()=>Upgrade("armor"));
   MakeText(smithGroup.transform,"Enhancements consume monster-dropped Iron Ore and coins. Maximum +5.",new Vector2(.08f,.08f),new Vector2(.92f,.28f),14);
   MakeButton(panel.transform,"CLOSE",new Vector2(.36f,.025f),new Vector2(.64f,.12f),Close);
   prompt.SetActive(false);panel.SetActive(false);
  }
  GameObject MakeGroup(string name){var go=new GameObject(name);go.transform.SetParent(panel.transform,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.04f,.14f);rt.anchorMax=new Vector2(.96f,.72f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;return go;}
  public void ShowPrompt(ShadowLordTownNPC npc){current=npc;if(prompt)prompt.SetActive(true);}
  public void HidePrompt(ShadowLordTownNPC npc){if(current!=npc)return;current=null;if(prompt)prompt.SetActive(false);Close();}
  void Talk(){if(current==null)return;panel.SetActive(true);prompt.SetActive(false);Refresh();}
  void Close(){if(panel)panel.SetActive(false);if(current!=null&&prompt)prompt.SetActive(true);}
  void Update(){if(!panel||!panel.activeSelf)return;refresh+=Time.unscaledDeltaTime;if(refresh>.4f){refresh=0;Refresh();}}
  void Refresh(){var gm=ShadowLordGameManager.Instance;if(gm==null||title==null)return;bool smith=current!=null&&current.service==ShadowLordTownNPC.Service.Blacksmith;title.text=smith?"BLACKSMITH  •  FORGE":"VILLAGE MERCHANT  •  PLAYER MARKET";status.text="COINS "+gm.data.coins+"   SLIME GEL "+gm.data.slimeGel+"   WOLF FANG "+gm.data.wolfFang+"   IRON ORE "+gm.data.ironOre+"   WOOD "+gm.data.wood+"   HERBS "+gm.data.herbs;merchantGroup.SetActive(!smith);smithGroup.SetActive(smith);}
  void Sell(string id){var gm=ShadowLordGameManager.Instance;if(current==null||current.service!=ShadowLordTownNPC.Service.Merchant||gm==null)return;if(!gm.SellAllLoot(id))Debug.Log("No matching loot to sell.");Refresh();}
  void Upgrade(string slot){var gm=ShadowLordGameManager.Instance;if(current==null||current.service!=ShadowLordTownNPC.Service.Blacksmith||gm==null)return;if(!gm.UpgradeEquipped(slot))Debug.Log("Equip looted gear first; check coins and Iron Ore.");Refresh();}
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){var go=new GameObject("Town Service Text");go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.86f,.68f);t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;return t;}
  Button MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){var go=new GameObject("Town Button "+label);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var image=go.AddComponent<Image>();image.color=new Color(.17f,.09f,.29f,.98f);var b=go.AddComponent<Button>();b.targetGraphic=image;b.onClick.AddListener(action);var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,14);t.color=new Color(1f,.88f,.65f);return b;}
 }
}