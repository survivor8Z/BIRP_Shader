Shader "Unlit/RefractBase"
{
    Properties
    {
        _RefractiveIndexA("RefractiveIndexA",Range(1,2))=1.2
        _RefractiveIndexB("RefractiveIndexB",Range(1,2))=1.4

        _Cube ("Cubemap", Cube) = "" {}
        _RefractAmount("RefractAmount",Range(0,1))=1
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "Queue" = "Geometry" }
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            samplerCUBE _Cube;
            fixed _RefractiveIndexA;
            fixed _RefractiveIndexB;
            fixed _RefractAmount;

            struct v2f
            {
                float4 pos:SV_POSITION;
                float3 worldRefr:TEXCOORD0;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;

            v2f vert (appdata_full v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                float3 wNormal = UnityObjectToWorldNormal(v.normal);
                float3 wPos = mul(unity_ObjectToWorld,v.vertex);
                float3 wViewDir = UnityWorldSpaceViewDir(wPos);
                o.worldRefr = refract(-normalize(wViewDir)
                    ,normalize(wNormal)
                    ,_RefractiveIndexA/_RefractiveIndexB);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 cubemapColor = texCUBE(_Cube,i.worldRefr);
                return cubemapColor * _RefractAmount;
            }
            ENDCG
        }
    }
}
