using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordWorldClock:MonoBehaviour {
  public enum Weather { Clear, Rain, Mist }
  public static ShadowLordWorldClock Instance {get;private set;}
  public Light sun;
  public float fullDayMinutes=24f;
  [Range(0f,24f)] public float hour=8f;
  public Weather weather=Weather.Clear;
  float weatherTimer;
  public bool IsNight=>hour<6f||hour>=19f;
  public string TimeLabel=>string.Format("{0:00}:{1:00}",Mathf.FloorToInt(hour),Mathf.FloorToInt((hour-Mathf.Floor(hour))*60f));
  public string WeatherLabel=>weather==Weather.Clear?"CLEAR":weather==Weather.Rain?"RAIN":"MIST";
  void Awake(){if(Instance!=null&&Instance!=this){Destroy(gameObject);return;}Instance=this;}
  void Start(){if(sun==null){var lightObject=new GameObject("Elarion Sun and Moon");sun=lightObject.AddComponent<Light>();sun.type=LightType.Directional;sun.shadows=LightShadows.Soft;}weatherTimer=Random.Range(180f,300f);ApplyLighting();}
  void Update(){
   hour+=Time.deltaTime*24f/(Mathf.Max(1f,fullDayMinutes)*60f);if(hour>=24f)hour-=24f;
   weatherTimer-=Time.deltaTime;if(weatherTimer<=0f){weather=(Weather)Random.Range(0,3);weatherTimer=Random.Range(180f,360f);Debug.Log("World weather changed: "+WeatherLabel);}
   ApplyLighting();
  }
  void ApplyLighting(){
   float daylight=Mathf.Clamp01((Mathf.Sin((hour-6f)/12f*Mathf.PI)+.12f)/1.12f);
   float weatherLight=weather==Weather.Mist ? 0.78f : weather==Weather.Rain ? 0.68f : 1f;
   float night=IsNight?1f:0f;
   sun.transform.rotation=Quaternion.Euler((hour/24f)*360f-90f, -32f,0f);
   sun.intensity=Mathf.Lerp(.12f,1.2f,daylight)*weatherLight;
   sun.color=Color.Lerp(new Color(.30f,.36f,.62f),new Color(1f,.88f,.70f),daylight);
   RenderSettings.ambientLight=Color.Lerp(new Color(.075f,.09f,.18f),new Color(.48f,.51f,.60f),daylight)*weatherLight;
   RenderSettings.fog=true;
   Color clearFog=Color.Lerp(new Color(.025f,.035f,.09f),new Color(.15f,.19f,.24f),daylight);
   if(weather==Weather.Mist){RenderSettings.fogColor=new Color(.38f,.42f,.47f);RenderSettings.fogDensity=.018f;}
   else if(weather==Weather.Rain){RenderSettings.fogColor=new Color(.12f,.16f,.21f);RenderSettings.fogDensity=.012f;}
   else{RenderSettings.fogColor=clearFog;RenderSettings.fogDensity=Mathf.Lerp(.009f,.004f,daylight);}
  }
 }
}