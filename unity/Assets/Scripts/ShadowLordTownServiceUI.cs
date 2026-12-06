using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordTownServiceUI:MonoBehaviour {
  GameObject prompt,panel,shopGroup,smithGroup; Text title,status; ShadowLordTownNPC current; float refresh;
  void Start(){Build();}
  void Build(){
   var canvas=GetComponent<Canvas>();if(!canvas)return;
   prompt=new GameObject("Town NPC Interaction Prompt");prompt.transform.SetParent(canvas.transform,false);var pr=prompt.AddComponent<RectTransform>();pr.anchorMin=new Vector2(.36f,.08f);pr.anchorMax=new Vector2(.64f,.17f);pr.offsetMin=Vector2.zero;pr.offsetMax=Vector2.zero;var pi=prompt.AddComponent<Image>();pi.color=new Color(.035f,.025f,.075f,.96f);MakeButton(prompt.transform,"TALK TO NPC",Vector2.zero,Vector2.one,Talk);
   panel=new GameObject("Town Service Window");panel.transform.SetParent(canvas.transform,false);var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.28f,.23f);rt.anchorMax=new Vector2(.72f,.78f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var bg=panel.AddComponent<Image>();bg.color=new Color(.025f,.02f,.065f,.98f);
   title=MakeText(panel.transform,"",new Vector2(.04f,.86f),new Vector2(.96f,.98f),21);
   status=MakeText(panel.transform,"",new Vector2(.05f,.70f),new Vector2(.95f,.84f),14);
   shopGroup=MakeGroup("Merchant Options");smithGroup=MakeGroup("Blacksmith Options");
   MakeButton(shopGroup.transform,"HEALING HERB  25 COINS",new Vector2(.08f,.72f),new Vector2(.92f,.86f),()=>BuyItem("healing_herb",25));
   MakeButton(shopGroup.transform,"IRON ORE  50 COINS",new Vector2(.08f,.54f),new Vector2(.92f,.68f),()=>BuyItem("iron_ore",50));
   MakeButton(shopGroup.transform,"SHADOW STAFF  100 COINS",new Vector2(.08f,.36f),new Vector2(.92f,.50f),()=>BuyGear("weapon","shadow_staff",100,1));
   MakeButton(shopGroup.transform,"BONE ARMOR  120 COINS",new Vector2(.08f,.18f),new Vector2(.92f,.32f),()=>BuyGear("armor","bone_armor",120,1));
   MakeButton(shopGroup.transform,"SOUL RING  150 COINS",new Vector2(.08f,.00f),new Vector2(.92f,.14f),()=>BuyGear("accessory","soul_ring",150,1));
   MakeButton(smithGroup.transform,"UPGRADE WEAPON",new Vector2(.08f,.57f),new Vector2(.92f,.75f),()=>Upgrade("weapon"));
   MakeButton(smithGroup.transform,"UPGRADE ARMOR",new Vector2(.08f,.34f),new Vector2(.92f,.52f),()=>Upgrade("armor"));
   MakeText(smithGroup.transform,"Maximum +5 ranks. Each upgrade consumes Iron Ore and coins.",new Vector2(.08f,.08f),new Vector2(.92f,.27f),14);
   MakeButton(panel.transform,"CLOSE",new Vector2(.36f,.025f),new Vector2(.64f,.12f),Close);
   prompt.SetActive(false);panel.SetActive(false);
  }
  GameObject MakeGroup(string name){var go=new GameObject(name);go.transform.SetParent(panel.transform,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.04f,.16f);rt.anchorMax=new Vector2(.96f,.68f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;return go;}
  public void ShowPrompt(ShadowLordTownNPC npc){current=npc;if(prompt)prompt.SetActive(true);}
  public void HidePrompt(ShadowLordTownNPC npc){if(current!=npc)return;current=null;if(prompt)prompt.SetActive(false);Close();}
  void Talk(){if(current==null)return;panel.SetActive(true);prompt.SetActive(false);Refresh();}
  void Close(){if(panel)panel.SetActive(false);if(current!=null&&prompt)prompt.SetActive(true);}
  void Update(){if(!panel||!panel.activeSelf)return;refresh+=Time.unscaledDeltaTime;if(refresh>.4f){refresh=0;Refresh();}}
  void Refresh(){
   var gm=ShadowLordGameManager.Instance;if(gm==null||title==null)return;
   bool smith=current!=null&&current.service==ShadowLordTownNPC.Service.Blacksmith;
   title.text=smith?"BLACKSMITH  •  FORGE":"VILLAGE MERCHANT  •  MARKET";
   status.text="COINS "+gm.data.coins+"   IRON ORE "+gm.data.ironOre+"\nWEAPON +"+gm.WeaponDamageBonus+" (rank "+gm.data.weaponUpgrade+"/5)   ARMOR "+gm.ArmorReduction+" (rank "+gm.data.armorUpgrade+"/5)";
   shopGroup.SetActive(!smith);smithGroup.SetActive(smith);
  }
  void BuyItem(string id,int price){var gm=ShadowLordGameManager.Instance;if(current==null||current.service!=ShadowLordTownNPC.Service.Merchant||gm==null)return;if(!gm.BuyItem(id,price))Debug.Log("Not enough coins.");Refresh();}
  void BuyGear(string slot,string id,int price,int level){var gm=ShadowLordGameManager.Instance;if(current==null||current.service!=ShadowLordTownNPC.Service.Merchant||gm==null)return;if(gm.data.level<level){Debug.Log("Required level "+level);return;}if(!gm.BuyAndEquip(slot,id,price))Debug.Log("Not enough coins.");Refresh();}
  void Upgrade(string slot){var gm=ShadowLordGameManager.Instance;if(current==null||current.service!=ShadowLordTownNPC.Service.Blacksmith||gm==null)return;if(!gm.UpgradeEquipped(slot))Debug.Log("Equip gear first; check coins and Iron Ore. Maximum rank is 5.");Refresh();}
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){var go=new GameObject("Town Service Text");go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.86f,.68f);t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;return t;}
  Button MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){var go=new GameObject("Town Button "+label);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var image=go.AddComponent<Image>();image.color=new Color(.17f,.09f,.29f,.98f);var b=go.AddComponent<Button>();b.targetGraphic=image;b.onClick.AddListener(action);var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,14);t.color=new Color(1f,.88f,.65f);return b;}
 }
}