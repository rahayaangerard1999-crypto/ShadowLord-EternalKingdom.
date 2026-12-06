using UnityEngine;
using UnityEngine.UI;
namespace ShadowLord {
 public sealed class ShadowLordMainMenu:MonoBehaviour {
  GameObject panel;
  void Start(){Time.timeScale=0;panel=new GameObject("ShadowLord Title Screen");panel.transform.SetParent(transform,false);var rt=panel.AddComponent<RectTransform>();rt.anchorMin=Vector2.zero;rt.anchorMax=Vector2.one;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var bg=panel.AddComponent<Image>();bg.color=new Color(.025f,.018f,.055f,.97f);
   AddText(panel.transform,"SHADOWLORD",new Vector2(.15f,.58f),new Vector2(.85f,.82f),74,new Color(.82f,.68f,.98f));AddText(panel.transform,"ETERNAL KINGDOM  •  THE NECROMANCER AWAKENS",new Vector2(.15f,.48f),new Vector2(.85f,.59f),28,new Color(.92f,.78f,.55f));AddText(panel.transform,"OFFLINE DEVELOPMENT BUILD  |  Guest character: Necromancer",new Vector2(.15f,.39f),new Vector2(.85f,.47f),20,Color.white);
   var button=new GameObject("Enter Kingdom");button.transform.SetParent(panel.transform,false);var br=button.AddComponent<RectTransform>();br.anchorMin=new Vector2(.36f,.19f);br.anchorMax=new Vector2(.64f,.32f);br.offsetMin=Vector2.zero;br.offsetMax=Vector2.zero;var image=button.AddComponent<Image>();image.color=new Color(.25f,.12f,.42f);var b=button.AddComponent<Button>();b.targetGraphic=image;b.onClick.AddListener(Enter);var label=AddText(button.transform,"ENTER KINGDOM",Vector2.zero,Vector2.one,30,Color.white);label.alignment=TextAnchor.MiddleCenter;
  }
  Text AddText(Transform parent,string value,Vector2 min,Vector2 max,int size,Color color){var go=new GameObject("Text "+value);go.transform.SetParent(parent,false);var rt=go.AddComponent<RectTransform>();rt.anchorMin=min;rt.anchorMax=max;rt.offsetMin=Vector2.zero;rt.offsetMax=Vector2.zero;var t=go.AddComponent<Text>();t.text=value;t.font=Resources.GetBuiltinResource<Font>("Arial.ttf");t.fontSize=size;t.alignment=TextAnchor.MiddleCenter;t.color=color;return t;}
  void Enter(){Time.timeScale=1;if(panel)panel.SetActive(false);}
  void OnDestroy(){Time.timeScale=1;}
 }
}