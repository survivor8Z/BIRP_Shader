Shader "Unlit/Sketch"
{
    Properties
    {
        _Color("Color",Color)=(1,1,1,1)
        _TileFactor("TileFactor",Float)=1
        //6张素描纹理贴图
        _Sketch0("Sketch0", 2D) = ""{}
        _Sketch1("Sketch1", 2D) = ""{}
        _Sketch2("Sketch2", 2D) = ""{}
        _Sketch3("Sketch3", 2D) = ""{}
        _Sketch4("Sketch4", 2D) = ""{}
        _Sketch5("Sketch5", 2D) = ""{}

        _OutLineColor("OutLineColor", Color) = (0,0,0,1)
        _OutLineWidth("OutLineWidth", Range(0,1)) = 0.04
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        Pass
        {
            Cull Front
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct v2f
            {
                float4 vertex :SV_POSITION;
            };
            //边缘线颜色 
            fixed4 _OutLineColor;
            //边缘线宽度
            float _OutLineWidth;

            v2f vert(appdata_base v)
            {
                v2f o;
                //这是把背面看不到的顶点朝法线方向去往外扩展 让模型变大
                v.vertex.xyz += normalize(v.normal)*_OutLineWidth;
                //再转换坐标到裁剪空间
                o.vertex = UnityObjectToClipPos(v.vertex);
                return o;
            }

            fixed4 frag(v2f i):SV_Target
            {
                //直接返回边缘线颜色 相当于背面是纯色
                return _OutLineColor;
            }

            ENDCG
        }
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            #include "AutoLight.cginc"

            fixed4 _Color;
            fixed _TileFactor;
            sampler2D _Sketch0;
            sampler2D _Sketch1;
            sampler2D _Sketch2;
            sampler2D _Sketch3;
            sampler2D _Sketch4;
            sampler2D _Sketch5;
            
            struct v2f
            {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
                //xyz分别代表第1、2、3张素描纹理的权重
                fixed3 sketchWeights0:TEXCOORD1;
                //xyz分别代表第4、5、6张素描纹理的权重
                fixed3 sketchWeights1:TEXCOORD2;
                float3 worldPos : TEXCOORD3;
                SHADOW_COORDS(4)
            };


            v2f vert (appdata_base v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.texcoord * _TileFactor;
                o.worldPos = mul(unity_ObjectToWorld,v.vertex);
                float3 wLightDir = normalize(WorldSpaceLightDir(v.vertex));
                float3 wNormal = UnityObjectToWorldNormal(v.normal);
                fixed diff = max(0,dot(wLightDir,wNormal));
                diff *=7 ;
                o.sketchWeights0=fixed3(0,0,0);
                o.sketchWeights1=fixed3(0,0,0);
                if(diff>6){

                }else if(diff>5)
                {
                    o.sketchWeights0.x=diff-5;
                }
                else if(diff>4)
                {
                    o.sketchWeights0.x=diff-4;
                    o.sketchWeights0.y = 1 - o.sketchWeights0.x;
                }
                else if(diff>3)
                {
                    o.sketchWeights0.y=diff-3;
                    o.sketchWeights0.z = 1 - o.sketchWeights0.y;
                }
                else if(diff>2)
                {
                    o.sketchWeights0.z=diff-2;
                    o.sketchWeights1.x = 1 - o.sketchWeights0.z;
                }
                else if(diff>1)
                {
                    o.sketchWeights1.x=diff-1;
                    o.sketchWeights1.y = 1 - o.sketchWeights1.x;
                }
                else
                {
                    o.sketchWeights1.y=diff;
                    o.sketchWeights1.z = 1 - o.sketchWeights1.y;
                }
                TRANSFER_SHADOW(o);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 sketchColor0 = tex2D(_Sketch0, i.uv) * i.sketchWeights0.x;
                fixed4 sketchColor1 = tex2D(_Sketch1, i.uv) * i.sketchWeights0.y;
                fixed4 sketchColor2 = tex2D(_Sketch2, i.uv) * i.sketchWeights0.z;
                fixed4 sketchColor3 = tex2D(_Sketch3, i.uv) * i.sketchWeights1.x;
                fixed4 sketchColor4 = tex2D(_Sketch4, i.uv) * i.sketchWeights1.y;
                fixed4 sketchColor5 = tex2D(_Sketch5, i.uv) * i.sketchWeights1.z;

                fixed4 whiteColor = fixed4(1,1,1,1) * (1 - i.sketchWeights0.x - i.sketchWeights0.y -i.sketchWeights0.z -
                                    i.sketchWeights1.x - i.sketchWeights1.y - i.sketchWeights1.z);
                fixed4 sketchClor = sketchColor0 + sketchColor1 + sketchColor2 + sketchColor3 + sketchColor4 +
                                    sketchColor5 + whiteColor;
                UNITY_LIGHT_ATTENUATION(atten, i, i.worldPos);
                return fixed4(sketchClor.rgb * atten * _Color.rgb, 1);
            }
            ENDCG
        }
    }
    Fallback "Diffuse"
}
