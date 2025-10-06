using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class BrightnessSaturationContrast : PostEffectBase
{
    [Range(0, 5)]
    public float Brightness;
    [Range(0, 5)]
    public float Saturation;
    [Range(0, 5)]
    public float Contrast;
    protected override void UpdateProperty()
    {
        if (material != null)
        {
            material.SetFloat("_Brightness", Brightness);
            material.SetFloat("_Saturation", Saturation);
            material.SetFloat("_Contrast", Contrast);
        }
    }
}
