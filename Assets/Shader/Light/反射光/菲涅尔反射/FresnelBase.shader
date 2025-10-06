Shader "Unlit/FresnelBase"
{
    Properties
    {
        _Cube ("Cubemap", Cube) = "white" {}
        _FresnelScale("FresnelScale",Range(0,1))=1
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "Queue"="Geometry"}
        Pass
        {
            Tags{"LightMode"="ForwardBase"}
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"
            #include "Lighting.cginc"

            samplerCUBE _Cube;
            float _FresnelScale;

            struct v2f
            {
                float4 pos:SV_POSITION;
                float3 wNormal:NORMAL;
                float3 worldRef1:TEXCOORD0;
                float3 worldViewDir:TEXCOORD1;
            };

            v2f vert (appdata_base v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.wNormal = UnityObjectToWorldNormal(v.normal);
                float3 worldPos = mul(unity_ObjectToWorld,v.vertex);
                o.worldViewDir = UnityWorldSpaceViewDir(worldPos);
                o.worldRef1 = reflect(-o.worldViewDir,o.wNormal);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 cubemapColor = texCUBE(_Cube,i.worldRef1);

                fixed fresnel = _FresnelScale + (1-_FresnelScale)*pow(1-dot(normalize(i.wNormal),normalize(i.worldViewDir)),5);

                return  cubemapColor*fresnel;
            }
            ENDCG
        }
    }
}
