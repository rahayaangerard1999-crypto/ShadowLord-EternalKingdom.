using UnityEngine;
namespace ShadowLord {
 public sealed class ShadowLordAudio:MonoBehaviour {
  AudioSource source;void Awake(){source=gameObject.AddComponent<AudioSource>();source.loop=true;source.volume=.16f;source.clip=CreateAmbient();source.Play();}
  AudioClip CreateAmbient(){int rate=22050,length=rate*4;float[] samples=new float[length];for(int i=0;i<length;i++){float t=(float)i/rate;samples[i]=(Mathf.Sin(2*Mathf.PI*55*t)+.35f*Mathf.Sin(2*Mathf.PI*82.4f*t))*.035f;}var clip=AudioClip.Create("Original Dark Ambient",length,1,rate,false);clip.SetData(samples,0);return clip;}
 }
}