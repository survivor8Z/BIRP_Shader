Shader "Unlit/Phong"
{
    Properties
    {
        _SpecularColor ("SpecularColor", Color) = (1, 1, 1, 1)
        _SpecularNum ("SpecularNum",Range(0,20))=1
        _MainColor("MainColor",Color) = (1,1,1,1)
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
            fixed4 _MainColor;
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

            fixed3 getSpecular(float3 wNormal,float3 wPos)
            {
                float3 viewDir = normalize(_WorldSpaceCameraPos.xyz - wPos);

                float3 lightDir = normalize(_WorldSpaceLightPos0.xyz);

                float3 reflectDir = reflect(-lightDir, wNormal);

                fixed3 color = _LightColor0.rgb * _SpecularColor.rgb*pow(max(0,dot(reflectDir,viewDir)),_SpecularNum);
                
                return color;
            }

            fixed3 getLambert(float3 wNormal){
                float3 lightDir = normalize(_WorldSpaceLightPos0.xyz);
                fixed3 color = _LightColor0.rgb * _MainColor.rgb * (dot(wNormal, lightDir) * 0.5 + 0.5);
                return color;
            }

            fixed4 frag(v2f i):SV_Target
            {
                float3 normal = normalize(i.wNormal); // 归一化法线
                float3 ambient = UNITY_LIGHTMODEL_AMBIENT * _MainColor.rgb;
                float3 diffuse = getLambert(normal);
                float3 specular = getSpecular(normal, i.wPos);
                float3 color = ambient + diffuse + specular;
                return fixed4(color, 1);
            }
            
            
            ENDCG
        }
    }
}
