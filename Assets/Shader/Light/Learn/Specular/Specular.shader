Shader "Unlit/SpecularF"
{
    Properties
    {
        _SpecularColor ("SpecularColor", Color) = (1, 1, 1, 1)
        _SpecularNum ("SpecularNum",Range(0,20))=1
    }
    SubShader
    {
        

        Pass
        {
            Tags{ "LightMode" = "ForwardBase"}
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            #include "Lighting.cginc"

            fixed4 _SpecularColor;
            float _SpecularNum;

            struct v2f{
                float4 pos : SV_POSITION;
                float3 wNormal : NORMAL;
                float3 wPos : TEXCOORD0;
            };

            v2f vert(appdata_base v){
                v2f data;
                data.pos = UnityObjectToClipPos(v.vertex);
                data.wNormal = UnityObjectToWorldNormal(v.normal);
                data.wPos = mul(unity_ObjectToWorld, v.vertex).xyz;
                return data;
            }

            fixed4 frag(v2f i):SV_Target
            {
                float3 viewDir = normalize(_WorldSpaceCameraPos.xyz - i.wPos);

                float3 lightDir = normalize(_WorldSpaceLightPos0.xyz);

                float3 reflectDir = reflect(-lightDir, i.wNormal);

                fixed3 color = _LightColor0.rgb * _SpecularColor.rgb*pow(max(0,dot(reflectDir,viewDir)),_SpecularNum);
                return fixed4(color, 1);
            }
            
            
            ENDCG
        }
    }
}
