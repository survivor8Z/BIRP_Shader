Shader "Unlit/Gradual"
{
    Properties
    {
        _SpecularColor ("SpecularColor", Color) = (1, 1, 1, 1)
        _SpecularNum ("SpecularNum",Range(0,20))=1
        _MainColor("MainColor",Color) = (1,1,1,1)
        _RampTex("RampTex",2D)=""{}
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
            sampler2D _RampTex;

            struct v2f
            {
                float4 pos : SV_POSITION;
                float3 wPos : TEXCOORD0;
                float3 wNormal : TEXCOORD1;
            };


            v2f vert (appdata_base v)
            {
                v2f data;
                data.pos =UnityObjectToClipPos(v.vertex);
                data.wPos = mul(unity_ObjectToWorld,v.vertex);
                data.wNormal = UnityObjectToWorldNormal(v.normal);
                
                return data;
                
            }

            fixed4 frag (v2f i) : SV_Target
            {
                float3 lightDir =normalize(_WorldSpaceLightPos0.xyz);

                fixed halfLambertNum = 0.5+0.5*dot(i.wNormal,lightDir);
                fixed3 diffuseColor = _MainColor.rgb*_LightColor0.rgb*tex2D(_RampTex,fixed2(halfLambertNum,halfLambertNum));
                
                float3 viewDir=normalize(UnityWorldSpaceViewDir(i.wPos));
                float3 halfA = normalize(viewDir+lightDir);
                fixed3 specularColor= _LightColor0.rgb
                    * _SpecularColor
                    * pow(max(0,dot(halfA,i.wNormal)),_SpecularNum);

                fixed3 color = UNITY_LIGHTMODEL_AMBIENT.rgb + diffuseColor + specularColor;
                return fixed4(color.rgb,1);
            }
            ENDCG
        }
    }
}
