using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordGuildUI:MonoBehaviour {
  GameObject prompt,panel;InputField guildName;Text title,status,quest,members,territory;Button createButton,recruitButton,donateButton,bossButton,warButton;bool nearby;float refresh;
  void Start(){Build();}
  void Build(){var canvas=GetComponent<Canvas>();if(!canvas)return;
   prompt=new GameObject("Guild Hall Prompt");prompt.transform.SetParent(canvas.transform,false);var pr=prompt.AddComponent<RectTransform>();pr.anchorMin=new Vector2(.36f,.19f);pr.anchorMax=new Vector2(.64f,.27f);pr.offsetMin=Vector2.zero;pr.offsetMax=Vector2.zero;prompt.AddComponent<Image>().color=new Color(.035f,.025f,.075f,.96f);MakeButton(prompt.transform,"GUILD MASTER",Vector2.zero,Vector2.one,Open);
   panel=new GameObject("Guild Hall Window");panel.transform.SetParent(canvas.transform,false);var rt=panel.AddComponent<RectTransform>();rt.anchorMin=new Vector2(.18f,.08f);rt.anchorMax=new Vector2(.82f,.92f);rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;panel.AddComponent<Image>().color=new Color(.025f,.02f,.065f,.98f);
   title=MakeText(panel.transform,"GUILD HALL",new Vector2(.04f,.88f),new Vector2(.96f,.98f),22);
   status=MakeText(panel.transform,"",new Vector2(.05f,.75f),new Vector2(.95f,.87f),16);
   quest=MakeText(panel.transform,"",new Vector2(.05f,.60f),new Vector2(.95f,.75f),14);
   members=MakeText(panel.transform,"",new Vector2(.05f,.39f),new Vector2(.95f,.60f),13);
   territory=MakeText(panel.transform,"",new Vector2(.05f,.30f),new Vector2(.95f,.39f),14);
   guildName=MakeInput(panel.transform,new Vector2(.12f,.21f),new Vector2(.88f,.29f));
   createButton=MakeButton(panel.transform,"CREATE GUILD",new Vector2(.12f,.105f),new Vector2(.88f,.195f),Create);
   donateButton=MakeButton(panel.transform,"DONATE 100 COINS",new Vector2(.05f,.20f),new Vector2(.48f,.29f),Donate);
   recruitButton=MakeButton(panel.transform,"RECRUIT MEMBER (100 COINS)",new Vector2(.52f,.20f),new Vector2(.95f,.29f),Recruit);
   bossButton=MakeButton(panel.transform,"GUILD BOSS",new Vector2(.05f,.105f),new Vector2(.48f,.195f),Boss);
   warButton=MakeButton(panel.transform,"DECLARE GUILD WAR",new Vector2(.52f,.105f),new Vector2(.95f,.195f),War);
   MakeButton(panel.transform,"CLOSE",new Vector2(.38f,.015f),new Vector2(.62f,.085f),Close);
   prompt.SetActive(false);panel.SetActive(false);
  }
  public void ShowPrompt(){nearby=true;if(prompt)prompt.SetActive(true);}
  public void HidePrompt(){nearby=false;if(prompt)prompt.SetActive(false);if(panel)panel.SetActive(false);}
  void Open(){if(!nearby)return;panel.SetActive(true);prompt.SetActive(false);Refresh();}
  void Close(){if(panel)panel.SetActive(false);if(nearby&&prompt)prompt.SetActive(true);}
  void Create(){var gm=ShadowLordGuildManager.Instance;if(gm==null)return;string name=guildName.text;if(string.IsNullOrWhiteSpace(name))name="Shadow Covenant";if(!gm.CreateGuild(name))Debug.Log("Guild already exists or name must contain 3-20 characters.");Refresh();}
  void Donate(){var gm=ShadowLordGuildManager.Instance;if(gm!=null&&!gm.Donate(100))Debug.Log("Need a guild and 100 coins.");Refresh();}
  void Recruit(){var gm=ShadowLordGuildManager.Instance;if(gm!=null&&!gm.RecruitMember())Debug.Log("Recruitment needs 100 coins and an available member slot.");Refresh();}
  void Boss(){var gm=ShadowLordGuildManager.Instance;if(gm!=null&&!gm.StartGuildBoss())Debug.Log("Guild Boss requires Guild Level 2 and no active boss.");Refresh();}
  void War(){var gm=ShadowLordGuildManager.Instance;if(gm!=null&&!gm.StartGuildWar())Debug.Log("War requires Guild Level 2 and at least two recruited members. A loss is possible.");Refresh();}
  void Update(){if(panel&&panel.activeSelf){refresh+=Time.unscaledDeltaTime;if(refresh>.5f){refresh=0;Refresh();}}}
  void Refresh(){var gm=ShadowLordGuildManager.Instance;if(gm==null)return;title.text=gm.HasGuild?gm.data.guildName.ToUpper()+"  •  GUILD HALL":"GUILD HALL  •  CREATE YOUR GUILD";status.text=gm.HasGuild?gm.StatusLine+"\nCONTRIBUTION "+gm.data.contribution+"  |  BOSS WINS "+gm.data.bossWins:"Create a guild with a name 3-20 characters.";
   quest.text=gm.HasGuild?"GUILD QUEST: Defeat 10 monsters ["+gm.data.questKills+"/10]"+(gm.data.guildQuestClaimed?" • COMPLETE":" • Reward: 300 coins, 5 Iron Ore, 300 EXP")+"\nWAR RECORD: "+gm.data.warsWon+" wins / "+gm.data.warsLost+" losses | Medals "+gm.data.warMedals:"Guilds can recruit companions, complete patrols and challenge rivals.";
   members.text=gm.HasGuild?BuildMemberText(gm):"Guild members and ranks will appear here after creation.";
   territory.text=gm.HasGuild?gm.TerritorySummary+"\nLAST WAR: "+gm.data.lastWarResult:"Territory ownership is earned through Guild War.";
   bool has=gm.HasGuild;guildName.gameObject.SetActive(!has);createButton.gameObject.SetActive(!has);donateButton.gameObject.SetActive(has);recruitButton.gameObject.SetActive(has);bossButton.gameObject.SetActive(has);warButton.gameObject.SetActive(has);
   if(has){donateButton.GetComponentInChildren<Text>().text="DONATE 100 COINS";recruitButton.GetComponentInChildren<Text>().text="RECRUIT ("+gm.data.members.Count+"/"+gm.MemberLimit+")";bossButton.GetComponentInChildren<Text>().text="GUILD BOSS (LV.2)";warButton.GetComponentInChildren<Text>().text="GUILD WAR (LV.2)";}
  }
  string BuildMemberText(ShadowLordGuildManager gm){string s="GUILD ROSTER  •  "+gm.MemberSummary+"\nPLAYER: Guild Leader";for(int i=0;i<gm.data.members.Count;i++){var m=gm.data.members[i];s+="\n"+(i+1)+". "+m.memberName+"  "+m.role+"  Lv."+m.level+"  ["+m.rank+"]";}return s;}
  InputField MakeInput(Transform parent,Vector2 min,Vector2 max){var go=new GameObject("Guild Name Input");go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;go.AddComponent<Image>().color=new Color(.12f,.1f,.17f);var input=go.AddComponent<InputField>();var textGo=new GameObject("Text");textGo.transform.SetParent(go.transform,false);var tr=textGo.AddComponent<RectTransform>();tr.anchorMin=Vector2.zero;tr.anchorMax=Vector2.one;tr.offsetMin=new Vector2(10,3);tr.offsetMax=new Vector2(-10,-3);var t=textGo.AddComponent<Text>();t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=16;t.color=Color.white;t.alignment=TextAnchor.MiddleCenter;input.textComponent=t;input.placeholder=MakeText(go.transform,"Guild name (3-20)",Vector2.zero,Vector2.one,14);return input;}
  Text MakeText(Transform parent,string value,Vector2 min,Vector2 max,int size){var go=new GameObject("Guild Text");go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=new Color(.96f,.86f,.68f);t.horizontalOverflow=HorizontalWrapMode.Wrap;t.verticalOverflow=VerticalWrapMode.Overflow;return t;}
  Button MakeButton(Transform parent,string label,Vector2 min,Vector2 max,UnityEngine.Events.UnityAction action){var go=new GameObject("Guild Button "+label);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var image=go.AddComponent<Image>();image.color=new Color(.17f,.09f,.29f,.98f);var b=go.AddComponent<Button>();b.targetGraphic=image;b.onClick.AddListener(action);var t=MakeText(go.transform,label,Vector2.zero,Vector2.one,13);t.color=new Color(1f,.88f,.65f);return b;}
 }
}