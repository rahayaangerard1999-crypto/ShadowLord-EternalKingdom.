using UnityEngine;
namespace ShadowLord {
    [RequireComponent(typeof(CharacterController))]
    public sealed class ShadowLordPlayerController : MonoBehaviour {
        public float moveSpeed=4.5f; public float gravity=-18f; CharacterController motor; Vector3 fall; Vector2 touchStart; int moveFinger=-1;
        void Awake(){ motor=GetComponent<CharacterController>(); }
        void Update(){
            Vector2 input=new Vector2(Input.GetAxisRaw("Horizontal"),Input.GetAxisRaw("Vertical"));
            if(Application.isMobilePlatform && Input.touchCount>0){
                foreach(var t in Input.touches){ if(t.position.x<Screen.width*.55f){ if(t.phase==TouchPhase.Began){moveFinger=t.fingerId;touchStart=t.position;} if(t.fingerId==moveFinger && t.phase!=TouchPhase.Ended && t.phase!=TouchPhase.Canceled) input=Vector2.ClampMagnitude((t.position-touchStart)/100f,1f); if(t.fingerId==moveFinger && (t.phase==TouchPhase.Ended||t.phase==TouchPhase.Canceled)){moveFinger=-1;input=Vector2.zero;} } }
            }
            var cam=Camera.main; Vector3 forward=cam?Vector3.ProjectOnPlane(cam.transform.forward,Vector3.up).normalized:Vector3.forward; Vector3 right=cam?Vector3.ProjectOnPlane(cam.transform.right,Vector3.up).normalized:Vector3.right;
            Vector3 direction=forward*input.y+right*input.x; if(direction.sqrMagnitude>1)direction.Normalize();
            motor.Move(direction*moveSpeed*Time.deltaTime); if(direction.sqrMagnitude>.01f)transform.rotation=Quaternion.Slerp(transform.rotation,Quaternion.LookRotation(direction),12f*Time.deltaTime);
            if(motor.isGrounded && fall.y<0)fall.y=-2f; fall.y+=gravity*Time.deltaTime;motor.Move(fall*Time.deltaTime);
        }
    }
    public sealed class ThirdPersonCamera:MonoBehaviour {
        public Transform target; public float distance=9f,height=6f,sensitivity=.12f; float yaw;
        void LateUpdate(){if(!target)return; if(Input.touchCount>0){var t=Input.GetTouch(Input.touchCount-1);if(t.position.x>Screen.width*.5f && t.phase==TouchPhase.Moved)yaw+=t.deltaPosition.x*sensitivity;} else if(Input.GetMouseButton(1))yaw+=Input.GetAxis("Mouse X")*3f;
            Vector3 offset=Quaternion.Euler(25,yaw,0)*new Vector3(0,height,-distance);transform.position=Vector3.Lerp(transform.position,target.position+offset,8f*Time.deltaTime);transform.LookAt(target.position+Vector3.up*1.25f);}
    }
}