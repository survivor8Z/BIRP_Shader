Shader "Unlit/NoiseFog"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _FogColor("FogColor", Color) = (1,1,1,1)
        _FogDensity("FogDensity", Float) = 1
        _FogStart("FogStart", Float) = 0
        _FogEnd("FogEnd", Float) = 10

        _Noise ("Noise", 2D) = "white" { }
        _NoiseAmount ("NoiseAmount", Float) = 1

        _FogXSpeed("FogXSpeed",Float)=0.1
        _FogYSpeed ("FogYSpeed", Float) = 0.1
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        ZTest Always 
        Cull Off
        ZWrite Off

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            sampler2D _MainTex;
            //纹素 用来判断翻转会使用
            half4 _MainTex_TexelSize;
            //深度纹理
            sampler2D _CameraDepthTexture;
            //雾相关的属性
            fixed4 _FogColor;
            fixed _FogDensity;
            float _FogStart;
            float _FogEnd;
            //矩阵相关 里面存储了 4条射线向量
            //0-左下 1-右下 2-右上 3-左上
            float4x4 _RayMatrix;

            sampler2D _Noise;
            float _NoiseAmount;
            float _FogXSpeed;
            float _FogYSpeed;

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float2 uv_depth : TEXCOORD1;
                float4 ray :TEXCOORD2;
                float4 vertex : SV_POSITION;
            };

            v2f vert (appdata_base v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = v.texcoord;
                o.uv_depth = v.texcoord;
                int index =0;
                if(v.texcoord.x>0.5 && v.texcoord.y <0.5)
                    index = 1;
                else if(v.texcoord.x>0.5 && v.texcoord.y>0.5)
                    index = 2;
                else if(v.texcoord.x<0.5 && v.texcoord.y>0.5)
                    index = 3;
                #if UNITY_UV_STARTS_AT_TOP
                    if(_MainTex_TexelSize.y < 0)
                    {
                        o.uv_depth.y = 1 - o.uv_depth.y;
                        index = 3 - index;
                    }
                #endif 
                o.ray = _RayMatrix[index];
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float linearDepth = LinearEyeDepth(SAMPLE_DEPTH_TEXTURE(_CameraDepthTexture,i.uv_depth));

                float3 worldPos = _WorldSpaceCameraPos + linearDepth*i.ray;

                //只需要改这里(都有世界坐标了就可以随便自定义了)
                float f = (_FogEnd - worldPos.y)/(_FogEnd - _FogStart);

                float2 speed = float2(_FogXSpeed, _FogYSpeed) * _Time.y;
                float noise = (tex2D(_Noise, i.uv + speed).r - 0.5)*_NoiseAmount;

                f = saturate(f * _FogDensity*(1+noise));

                fixed3 color = lerp(tex2D(_MainTex,i.uv).rgb,_FogColor.rgb,f);

                return fixed4(color,1);
            }
            ENDCG
        }
    }
    Fallback Off
}
