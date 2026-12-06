using UnityEngine;

namespace ShadowLord {
    // Lightweight procedural animation for the first playable Necromancer.
    // Replaceable by a full humanoid rig/Animator Controller when final art is integrated.
    public sealed class ShadowLordCharacterAnimator : MonoBehaviour {
        public Transform leftArm, rightArm, leftLeg, rightLeg, cloak;
        Vector3 cloakStart;
        void Start(){ if(cloak) cloakStart=cloak.localPosition; }
        void Update(){
            float speed=new Vector3(Input.GetAxisRaw("Horizontal"),0,Input.GetAxisRaw("Vertical")).magnitude;
            float t=Time.time* (speed>.1f?9f:2.1f);
            float swing=speed>.1f?Mathf.Sin(t)*.48f:Mathf.Sin(t)*.035f;
            if(leftArm) leftArm.localRotation=Quaternion.Euler(swing*55f,0,0);
            if(rightArm) rightArm.localRotation=Quaternion.Euler(-swing*55f,0,0);
            if(leftLeg) leftLeg.localRotation=Quaternion.Euler(-swing*65f,0,0);
            if(rightLeg) rightLeg.localRotation=Quaternion.Euler(swing*65f,0,0);
            if(cloak){var p=cloakStart;p.x=Mathf.Sin(t*.7f)*.025f;p.y=cloakStart.y+Mathf.Sin(t)*.035f;cloak.localPosition=p;cloak.localRotation=Quaternion.Euler(Mathf.Sin(t)*2f,0,Mathf.Sin(t*.6f)*2f);}
        }
    }
}