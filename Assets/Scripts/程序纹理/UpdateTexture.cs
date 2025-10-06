using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class UpdateTexture : MonoBehaviour
{
    public int width;
    public int height;
    public int tileCount = 8;
    public Color color1 = Color.white;
    public Color color2 = Color.black;
    public void UpdateTex()
    {
        Texture2D tex = new Texture2D(width, height);

        tex.filterMode = FilterMode.Point;
        for(int x = 0;x< tex.width; x++)
        {
            for(int y = 0;y< tex.height; y++)
            {
                if (x / (width / tileCount) % 2 == y / (height/tileCount) % 2)
                {
                    tex.SetPixel(x, y, color1);
                }
                else
                {
                    tex.SetPixel(x,y, color2);  
                }
            }
        }
        tex.Apply();

        Renderer renderer = GetComponent<Renderer>();
        if(renderer != null)
        {
            renderer.sharedMaterial.mainTexture = tex;
        }
    }
}
