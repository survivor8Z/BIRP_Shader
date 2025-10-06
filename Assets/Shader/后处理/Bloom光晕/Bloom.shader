Shader "Unlit/Bloom"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}

        _Bloom("Bloom",2D)=""{}

        _LuminanceThreshold("LuminanceThreshold",Float) = 0.5

        _BlurSize("BlurSize",Float)=1
    }
    SubShader
    {
        CGINCLUDE
        #include "UnityCG.cginc"
        sampler2D _MainTex;
        float4 _MainTex_ST;
        half4 _MainTex_TexelSize;
        sampler2D _Bloom;
        float _LuminanceThreshold;
        float _BlurSize;
        fixed luminance(fixed4 color)
        {
            return 0.2125*color.r + 0.7154*color.g + 0.0721*color.b;
        }
        struct v2f
        {
            float2 uv : TEXCOORD0;
            float4 vertex : SV_POSITION;
        };
        ENDCG
        

        Tags { "RenderType"="Opaque" }
        ZTest Always
        Cull Off
        ZWrite Off


        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            v2f vert (appdata_base v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.texcoord, _MainTex);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 color = tex2D(_MainTex,i.uv);
                fixed value = clamp(luminance(color)-_LuminanceThreshold,0,1);
                return color * value;
            }
            ENDCG
        }

        UsePass "Unlit/GaussianBlurBase/GAUSSIAN_BLUR_HORIZONTAL"
        UsePass "Unlit/GaussianBlurBase/GAUSSIAN_BLUR_VERTICAL"

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            struct v2fBloom
            {
                float4 pos:SV_POSITION;
                half4 uv:TEXCOORD0;
            };

            v2fBloom vert (appdata_base v)
            {
                v2fBloom o;

                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv.xy = v.texcoord;
                o.uv.zw = v.texcoord;

                //用宏去判断uv坐标是否被翻转
                #if UNITY_UV_STARTS_AT_TOP
                //如果纹素的y小于0 为负数 表示需要对Y轴进行调整
                if(_MainTex_TexelSize.y < 0)
                    o.uv.w = 1 - o.uv.w;
                #endif

                return o;
            }

            fixed4 frag (v2fBloom i) : SV_Target
            {
                return tex2D(_MainTex,i.uv.xy) + tex2D(_Bloom,i.uv.zw);
            }
            ENDCG
        }
    }
    Fallback Off
}
