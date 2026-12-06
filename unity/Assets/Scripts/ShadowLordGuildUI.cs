using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordGuildUI:MonoBehaviour {
  GameObject prompt,panel;InputField guildName;Text title,status,quest;bool nearby;float refresh;
  void Start(){Build();}
  void Build(){var canvas=GetComponent<Canvas>();if(!canvas)return;
   prompt=new GameObject("Guild Hall Prompt");prompt.transform.SetParent(canvas.transform,false);var pr=prompt.AddComponent<RectTransform>();pr.anchorMin=new Vector2(.36f,.19f);pr.anchorMax=new Vector2(.64f,.27f);pr.offsetMin=Vector2.zero;pr.offsetMax=Vector2.zero;var pi=prompt.AddComponent<Image>();pi.color=new Color(.035f,.025f,.075f,.96f);MakeButton(prompt.transform,"GUILD MASTER",Vector2.zero,Vector2.one,Open);
   panel=new GameObject("Guild Hall Window");panel.transform.SetParent(canvas.transform,false);var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.22f,.18f);rt.anchorMax=new Vector2(.78f,.84f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;panel.AddComponent<Image>().color=new Color(.025f,.02f,.065f,.98f);
   title=MakeText(panel.transform,"SHADOW COVENANT",new Vector2(.05f,.87f),new Vector2(.95f,.98f),22);
   status=MakeText(panel.transform,"",new Vector2(.06f,.73f),new Vector2(.94f,.86f),16);
   quest=MakeText(panel.transform,"",new Vector2(.06f,.55f),new Vector2(.94f,.71f),15);
   guildName=MakeInput(panel.transform,new Vector2(.12f,.43f),new Vector2(.88f,.53f));
   MakeButton(panel.transform,"CREATE GUILD",new Vector2(.12f,.32f),new Vector2(.88f,.42f),Create);
   MakeButton(panel.transform,"DONATE 100 COINS (+50 GUILD EXP)",new Vector2(.12f,.21f),new Vector2(.88f,.31f),Donate);
   MakeButton(panel.transform,"START GUILD BOSS (GUILD LV.2)",new Vector2(.12f,.10f),new Vector2(.88f,.20f),Boss);
   MakeButton(panel.transform,"CLOSE",new Vector2(.36f,.015f),new Vector2(.64f,.085f),Close);
   prompt.SetActive(false);panel.SetActive(false);
  }
  public void ShowPrompt(){nearby=true;if(prompt)prompt.SetActive(true);}
  public void HidePrompt(){nearby=false;if(prompt)prompt.SetActive(false);if(panel)panel.SetActive(false);}
  void Open(){if(!nearby)return;panel.SetActive(true);prompt.SetActive(false);Refresh();}
  void Close(){if(panel)panel.SetActive(false);if(nearby&&prompt)prompt.SetActive(true);}
  void Create(){var gm=ShadowLordGuildManager.Instance;if(gm==null)return;string name=guildName.text;if(string.IsNullOrWhiteSpace(name))name="Shadow Covenant";if(!gm.CreateGuild(name))Debug.Log("Guild already exists or name must contain 3-20 characters.");Refresh();}
  void Donate(){var gm=ShadowLordGuildManager.Instance;if(gm!=null&&!gm.Donate(100))Debug.Log("Create a guild first and ensure you have 100 coins.");Refresh();}
  void Boss(){var gm=ShadowLordGuildManager.Instance;if(gm!=null&&!gm.StartGuildBoss())Debug.Log("Guild Boss requires a guild, level 2 and no active boss.");Refresh();}
  void Update(){if(panel&&panel.activeSelf){refresh+=Time.unscaledDeltaTime;if(refresh>.5f){refresh=0;Refresh();}}}
  void Refresh(){var gm=ShadowLordGuildManager.Instance;if(gm==null)return;title.text=gm.HasGuild?gm.data.guildName.ToUpper()+"  •  GUILD HALL":"GUILD HALL  •  CREATE YOUR GUILD";status.text=gm.HasGuild?gm.StatusLine+"\nCONTRIBUTION "+gm.data.contribution+" COINS  |  BOSS WINS "+gm.data.bossWins:"Create your own guild. Name length: 3-20 characters.";quest.text=gm.HasGuild?"GUILD QUEST: Defeat 10 monsters  ["+gm.data.questKills+"/10]"+(gm.data.guildQuestClaimed?"  •  REWARD CLAIMED":"  •  Reward: 300 coins, 5 Iron Ore, 300 Guild EXP"):"Guild members can contribute, complete patrols and challenge the Guild Warden.";guildName.gameObject.SetActive(!gm.HasGuild);}
  InputField MakeInput(Transform parent,Vector2 min,Vector2 max){var go=new GameObject("Guild Name Input");go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;go.AddComponent<Image>().color=new Color(.12f,.1f,.17f);var input=go.AddComponent<InputField>();var textGo=new GameObject("Text");textGo.transform.SetParent(go.transform,false);var tr=textGo.AddComponent<RectTransform>();tr.anchorMin=Vector2.zero;tr.anchorMax=Vector2.one;tr.offsetMin=new Vector2(10,3);tr.offsetMax=new Vector2(-10,-3);var t=textGo.AddComponent<Text>();t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=16;t.color=Color.white;t.alignment=TextAnchor.MiddleCenter;input.textComponent=t;input.placeholder=MakeText(go.transform,"Guild name (3-20)",Vector2.zero,Vector2.one,14);return input;}
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){var go=new GameObject("Guild Text");go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.86f,.68f);t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;return t;}
  Button MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){var go=new GameObject("Guild Button "+label);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var image=go.AddComponent<Image>();image.color=new Color(.17f,.09f,.29f,.98f);var b=go.AddComponent<Button>();b.targetGraphic=image;b.onClick.AddListener(action);var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,14);t.color=new Color(1f,.88f,.65f);return b;}
 }
}