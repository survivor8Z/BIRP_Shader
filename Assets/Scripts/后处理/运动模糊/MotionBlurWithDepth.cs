using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class MotionBlurWithDepth : PostEffectBase
{
    [Range(0.0f, 1.0f)]
    public float blurSize;
    private Matrix4x4 frontWorldToClipMatrix;

    private void Start()
    {
        Camera.main.depthTextureMode = DepthTextureMode.Depth;
    }
    private void OnEnable()
    {
        frontWorldToClipMatrix = Camera.main.projectionMatrix
                                 * Camera.main.worldToCameraMatrix;
    }
    protected override void OnRenderImage(RenderTexture source, RenderTexture destination)
    {
        if(material != null)
        {
            material.SetFloat("_BlurSize", blurSize);
            material.SetMatrix("_FrontWorldToClipMatrix",frontWorldToClipMatrix);
            frontWorldToClipMatrix = Camera.main.projectionMatrix 
                                     * Camera.main.worldToCameraMatrix;
            material.SetMatrix("_ClipToWorldMatrix", frontWorldToClipMatrix.inverse);
            Graphics.Blit(source, destination, material);

        }
        else
            Graphics.Blit(source, destination);
    }
}
