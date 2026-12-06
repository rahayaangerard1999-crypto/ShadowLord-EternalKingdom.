using System.Collections.Generic;
using UnityEngine;
namespace ShadowLord {
    public sealed class ShadowArmyManager:MonoBehaviour {
        [System.Serializable] public class Shadow { public string monsterName; public int level=1; public int hp=100; public int xp; public bool dead; public GameObject visual; }
        public List<Shadow> army=new List<Shadow>(); public bool autoFarm=true; public float patrolRadius=24f; public int materials; Vector3 home;
        void Start(){home=transform.position;}
        public bool ExtractMonster(string monsterName,int level=1){if(army.Count>=12)return false;var s=new Shadow{monsterName=monsterName,level=level,hp=80+level*12};s.visual=ShadowLordBootstrap.BuildHumanoid("Undead "+monsterName,home+Random.insideUnitSphere*2f,false);var r=s.visual.GetComponentInChildren<Renderer>();if(r){var m=new Material(r.sharedMaterial);m.color=new Color(.18f,.12f,.3f);r.material=m;}army.Add(s);return true;}
        public void ShadowKilled(int index){if(index<0||index>=army.Count)return;var s=army[index];s.dead=true;if(s.visual)Destroy(s.visual);army.RemoveAt(index);}
        void Update(){if(!autoFarm||army.Count==0)return;foreach(var s in army){if(s.dead||!s.visual)continue;var target=home+new Vector3(Mathf.Sin(Time.time*.18f+s.level)*patrolRadius,0,Mathf.Cos(Time.time*.15f+s.level)*patrolRadius);s.visual.transform.position=Vector3.MoveTowards(s.visual.transform.position,target,1.4f*Time.deltaTime);}}
    }
}