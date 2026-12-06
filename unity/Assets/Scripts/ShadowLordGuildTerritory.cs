using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordGuildTerritory:MonoBehaviour {
  public Renderer bannerRenderer; Material neutral,owned;
  void Awake(){neutral=new Material(Shader.Find("Standard"));neutral.color=new Color(.35f,.35f,.4f);owned=new Material(Shader.Find("Standard"));owned.color=new Color(.45f,.08f,.85f);owned.EnableKeyword("_EMISSION");owned.SetColor("_EmissionColor",new Color(.3f,.02f,.8f)*1.8f);}
  void Start(){var gm=ShadowLordGuildManager.Instance;SetOwned(gm!=null&&!string.IsNullOrEmpty(gm.data.territoryName));}
  public void SetOwned(bool value){if(bannerRenderer)bannerRenderer.sharedMaterial=value?owned:neutral;var label=GetComponentInChildren<TextMesh>();if(label)label.text=value?"GUILD TERRITORY":"NEUTRAL OUTPOST";}
 }
}