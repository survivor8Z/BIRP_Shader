Shader "Unlit/MotionBlurWithDepth"
{
    //感觉基本不太能用,摄像机移动的时候会鬼畜
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _BlurSize("BlurSize", Float) = 0.5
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
            float4 _MainTex_ST;
            float4 _MainTex_TexelSize;
            fixed _BlurSize;
            sampler2D _CameraDepthTexture;
            float4x4 _ClipToWorldMatrix;
            float4x4 _FrontWorldToClipMatrix;

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float2 uv_depth : TEXCOORD1;
                float4 vertex : SV_POSITION;
            };

            v2f vert (appdata_base v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.texcoord, _MainTex);
                o.uv_depth = TRANSFORM_TEX(v.texcoord, _MainTex);
                 #if UNITY_UV_STARTS_AT_TOP
                    if (_MainTex_TexelSize.y < 0)
                        o.uv_depth.y = 1 - o.uv_depth.y;
                #endif
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float depth = SAMPLE_DEPTH_TEXTURE(_CameraDepthTexture,i.uv_depth);

                float4 nowClipPos = float4(i.uv.x * 2 - 1, i.uv.y * 2 - 1, depth * 2 - 1, 1);

                float4 worldPos = mul(_ClipToWorldMatrix,nowClipPos);

                worldPos /=worldPos.w;

                float4 oldClipPos = mul(_FrontWorldToClipMatrix,worldPos);

                oldClipPos /= oldClipPos.w;

                float2 moveDir = (nowClipPos.xy - oldClipPos.xy)/2;

                float2 uv = i.uv;
                float4 color = float4(0,0,0,0);
                for(int j=0;j<3;j++)
                {
                    color += tex2D(_MainTex,uv);
                    uv += moveDir * _BlurSize;
                }
                color /=3;
                return fixed4(color.rgb,1);

            }
            ENDCG
        }
    }
    Fallback Off
}
