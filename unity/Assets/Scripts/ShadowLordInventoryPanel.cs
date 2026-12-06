using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordInventoryPanel:MonoBehaviour {
  GameObject panel; Text summary,itemList,equipment; float refresh;
  void Start(){var canvas=GetComponent<Canvas>();if(!canvas)return;MakeButton(canvas.transform,"BAG",new Vector2(.215f,.20f),new Vector2(.34f,.28f),Toggle);BuildPanel(canvas.transform);}
  void BuildPanel(Transform parent){
   panel=new GameObject("Player Inventory and Equipment");panel.transform.SetParent(parent,false);
   var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.29f,.20f);rt.anchorMax=new Vector2(.72f,.80f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;
   var bg=panel.AddComponent<Image>();bg.color=new Color(.025f,.02f,.065f,.97f);
   MakeText(panel.transform,"INVENTORY & EQUIPMENT",new Vector2(.04f,.91f),new Vector2(.96f,.99f),21);
   summary=MakeText(panel.transform,"",new Vector2(.04f,.82f),new Vector2(.96f,.90f),14);
   itemList=MakeText(panel.transform,"",new Vector2(.05f,.48f),new Vector2(.47f,.80f),15);itemList.alignment=TextAnchor.UpperLeft;
   equipment=MakeText(panel.transform,"",new Vector2(.52f,.48f),new Vector2(.96f,.80f),14);equipment.alignment=TextAnchor.UpperLeft;
   MakeButton(panel.transform,"USE HERB +45 HP",new Vector2(.05f,.37f),new Vector2(.46f,.45f),UseHerb);
   MakeButton(panel.transform,"SHADOW STAFF 100",new Vector2(.05f,.26f),new Vector2(.47f,.35f),()=>Buy("weapon","shadow_staff",100));
   MakeButton(panel.transform,"BONE ARMOR 120",new Vector2(.52f,.26f),new Vector2(.95f,.35f),()=>Buy("armor","bone_armor",120));
   MakeButton(panel.transform,"SOUL RING 150",new Vector2(.05f,.15f),new Vector2(.47f,.24f),()=>Buy("accessory","soul_ring",150));
   MakeButton(panel.transform,"CLOSE",new Vector2(.52f,.15f),new Vector2(.95f,.24f),Toggle);
   panel.SetActive(false);
  }
  void Toggle(){if(panel)panel.SetActive(!panel.activeSelf);Refresh();}
  void Update(){if(!panel||!panel.activeSelf)return;refresh+=Time.unscaledDeltaTime;if(refresh<.3f)return;refresh=0;Refresh();}
  void Buy(string slot,string id,int price){var gm=ShadowLordGameManager.Instance;if(gm==null)return;if(gm.BuyAndEquip(slot,id,price))Refresh();else Debug.Log("Not enough coins to buy "+id);}
  void UseHerb(){var gm=ShadowLordGameManager.Instance;if(gm==null||gm.data.herbs<=0||gm.data.hp>=gm.EffectiveMaxHp)return;gm.data.herbs--;gm.data.hp=Mathf.Min(gm.EffectiveMaxHp,gm.data.hp+45);gm.Save();Refresh();}
  void Refresh(){
   var gm=ShadowLordGameManager.Instance;if(gm==null||summary==null||itemList==null||equipment==null)return;
   summary.text="LV "+gm.data.level+"   COINS "+gm.data.coins+"   HP "+gm.data.hp+"/"+gm.EffectiveMaxHp+"   MP "+gm.data.mana+"/"+gm.EffectiveMaxMana;
   itemList.text="MATERIALS & ITEMS\n\nABYSS SIGIL  "+gm.data.abyssSigils+"\nHEALING HERB  "+gm.data.herbs+"\nSLIME GEL  "+gm.data.slimeGel+"\nWOLF FANG  "+gm.data.wolfFang+"\nIRON ORE  "+gm.data.ironOre+"\n\nAbyss Sigil opens harder dungeons";
   equipment.text="EQUIPPED GEAR\n\nWEAPON: "+(string.IsNullOrEmpty(gm.data.equippedWeapon)?"None":gm.data.equippedWeapon)+"\nARMOR: "+(string.IsNullOrEmpty(gm.data.equippedArmor)?"None":gm.data.equippedArmor)+"\nACCESSORY: "+(string.IsNullOrEmpty(gm.data.equippedAccessory)?"None":gm.data.equippedAccessory)+"\n\nAttack bonus: +"+gm.WeaponDamageBonus+"\nDamage reduction: "+gm.ArmorReduction+"\nBonus HP: +"+gm.AccessoryHpBonus+"\nBonus MP: +"+gm.AccessoryManaBonus;
  }
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){var go=new GameObject("Inventory Text");go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.86f,.68f);t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;return t;}
  void MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){var go=new GameObject("Inventory Button "+label);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var image=go.AddComponent<Image>();image.color=new Color(.17f,.09f,.29f,.98f);var button=go.AddComponent<Button>();button.targetGraphic=image;button.onClick.AddListener(action);var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,14);t.color=new Color(1f,.88f,.65f);}
 }
}