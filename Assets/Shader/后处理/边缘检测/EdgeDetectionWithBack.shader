Shader "Unlit/EdgeDetectionWithBack"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        //边缘线的颜色
        _EdgeColor("EdgeColor", Color) = (0,0,0,0)

         _BackgroundExtent("BackgroundExtent", Range(0,1)) = 0

        _BackgroundColor("BackgroundColor", Color) = (1,1,1,1)
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"


            struct v2f
            {
                half2 uv[9] : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            //Unity内置纹素变量
            half4 _MainTex_TexelSize;
            fixed4 _EdgeColor;
            fixed _BackgroundExtent;
            fixed4 _BackgroundColor;

            v2f vert (appdata_base v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                
                half2 uv = v.texcoord;
                o.uv[0] = uv + _MainTex_TexelSize.xy * half2(-1, -1);
                o.uv[1] = uv + _MainTex_TexelSize.xy * half2(0, -1);
                o.uv[2] = uv + _MainTex_TexelSize.xy * half2(1, -1);
                o.uv[3] = uv + _MainTex_TexelSize.xy * half2(-1, 0);
                o.uv[4] = uv + _MainTex_TexelSize.xy * half2(0, 0);
                o.uv[5] = uv + _MainTex_TexelSize.xy * half2(1, 0);
                o.uv[6] = uv + _MainTex_TexelSize.xy * half2(-1, 1);
                o.uv[7] = uv + _MainTex_TexelSize.xy * half2(0, 1);
                o.uv[8] = uv + _MainTex_TexelSize.xy * half2(1, 1);
                
                return o;
            }

            fixed calcLuminance(fixed4 color)
            {
                return 0.2126*color.r + 0.7152*color.g + 0.722*color.b;
            }

            half Sobel(v2f i)
            {
                half Gx[9] = {-1, -2, -1,
                               0,  0,  0,
                               1,  2,  1};
                half Gy[9] = {-1,  0,  1,
                              -2,  0,  2,
                              -1,  0,  1};
                half L;
                half edgeX = 0;
                half edgeY = 0;
                for(int j=0;j<9;j++)
                {
                    L = calcLuminance(tex2D(_MainTex,i.uv[j]));
                    edgeX += L*Gx[j];
                    edgeY += L*Gy[j];
                }
                return abs(edgeX)+abs(edgeY);
            }

            fixed4 frag (v2f i) : SV_Target
            {
                half edge = Sobel(i);
                fixed4 withEdgeColor = lerp(tex2D(_MainTex,i.uv[4]),_EdgeColor,edge);
                fixed4 onlyEdgeColor = lerp(_BackgroundColor,_EdgeColor,edge);
                return lerp(withEdgeColor,onlyEdgeColor,_BackgroundExtent);
            }
            ENDCG
        }
    }
}
