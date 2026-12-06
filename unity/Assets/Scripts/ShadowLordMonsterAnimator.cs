using UnityEngine;

namespace ShadowLord {
 public sealed class ShadowLordMonsterAnimator : MonoBehaviour {
  string monsterId; bool boss; bool shadowMode; Transform slimeCore, wolfTail; Transform[] wolfLegs=new Transform[4]; Transform[] skeletonArms=new Transform[2]; Vector3 coreScale; Vector3 corePosition; float phase; Vector3 rootPosition;
  public void SetShadowMode(){shadowMode=true;}\n  public void Configure(string id,bool isBoss) {
   monsterId=id; boss=isBoss; phase=Random.value*6.28f; rootPosition=transform.position;
   foreach(Transform t in GetComponentsInChildren<Transform>(true)) {
    if(t.name=="Slime Core"){slimeCore=t;coreScale=t.localScale;corePosition=t.localPosition;}
    else if(t.name=="Wolf Tail") wolfTail=t;
    else if(t.name=="Wolf Leg") { for(int i=0;i<wolfLegs.Length;i++) if(wolfLegs[i]==null){wolfLegs[i]=t;break;} }
    else if(t.name=="Arm Bone") { for(int i=0;i<skeletonArms.Length;i++) if(skeletonArms[i]==null){skeletonArms[i]=t;break;} }
   }
  }
  void Update() {
   float t=Time.time+phase;
   if(slimeCore!=null) {
    float pulse=1f+Mathf.Sin(t*3.2f)*(boss ? .12f : .075f);
    slimeCore.localScale=new Vector3(coreScale.x*pulse,coreScale.y*(2f-pulse),coreScale.z*pulse);
    slimeCore.localPosition=corePosition+Vector3.up*(Mathf.Sin(t*2.1f)*.07f);
   }
   if(wolfTail!=null) wolfTail.localRotation=Quaternion.Euler(55f,Mathf.Sin(t*3.5f)*24f,Mathf.Sin(t*2.2f)*12f);
   for(int i=0;i<wolfLegs.Length;i++) if(wolfLegs[i]!=null)
    wolfLegs[i].localRotation=Quaternion.Euler(Mathf.Sin(t*5f+(i%2)*Mathf.PI)*13f,0,0);
   for(int i=0;i<skeletonArms.Length;i++) if(skeletonArms[i]!=null)
    skeletonArms[i].localRotation=Quaternion.Euler(Mathf.Sin(t*1.8f+i*.7f)*(boss?22f:11f),0,0);
   if(boss&&!shadowMode) transform.position=rootPosition+Vector3.up*(Mathf.Sin(t*1.5f)*.045f);
  }
 }
}