Shader "Unlit/ReflectBase"
{
    Properties
    {
        _Cube ("Cubemap", Cube) = "white" {}
        _Reflectivity("Reflectivity",Range(0,1))=1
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
            float _Reflectivity;

            struct v2f
            {
                float4 pos:SV_POSITION;
                float3 worldRef1:TEXCOORD0;
            };

            v2f vert (appdata_base v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                float3 worldNormal = UnityObjectToWorldNormal(v.normal);
                float3 worldPos = mul(unity_ObjectToWorld,v.vertex);
                float3 worldViewDir = UnityWorldSpaceViewDir(worldPos);
                o.worldRef1 = reflect(-worldViewDir,worldNormal);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 cubemapColor = texCUBE(_Cube,i.worldRef1);
                return  cubemapColor*_Reflectivity;
            }
            ENDCG
        }
    }
}
