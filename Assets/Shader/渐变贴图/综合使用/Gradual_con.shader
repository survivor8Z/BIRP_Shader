Shader "Unlit/Gradual_con"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _MainColor("MainColor",Color)=(1,1,1,1)
        _SpecularColor("SpecularColor",Color)=(1,1,1,1)
        _SpecularNum("SpecularNum",Range(16,256))=15
        _RampTex("RampTex",2D)=""{}
    }
    SubShader
    {
        Pass
        {
            Tags { "RenderType"="Opaque" }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            sampler2D _MainTex;
            float4 _MainTex_ST;

            fixed4 _MainColor;
            fixed4 _SpecularColor;
            float _SpecularNum;
            sampler2D _RampTex;

            struct v2f
            {
                float4 pos:SV_POSITION;
                float2 uv:TEXCOORD0;
                float3 wNormal:NORMAL;
                float3 wPos:TEXCOORD1;

            };

            v2f vert (appdata_base v)
            {
               v2f data;
               data.pos=UnityObjectToClipPos(v.vertex);
               data.uv = _MainTex_ST.xy*v.texcoord.xy+_MainTex_ST.zw;
               data.wNormal = UnityObjectToWorldNormal(v.normal);
               data.wPos = mul(unity_ObjectToWorld,v.vertex);
               return data;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed3 albedo = tex2D(_MainTex,i.uv).rgb
                    *_MainColor.rgb;
                float3 lightDir = normalize(_WorldSpaceLightPos0.xyz);
                fixed halfLambertNum = 0.5+0.5*dot(i.wNormal,lightDir);
                fixed3 lambertColor = _LightColor0.rgb
                    * albedo.rgb 
                    * tex2D(_RampTex,fixed2(halfLambertNum,halfLambertNum));

                float3 viewDir=normalize(UnityWorldSpaceViewDir(i.wPos));
                float3 halfA = normalize(viewDir+lightDir);
                fixed3 specularColor= _LightColor0.rgb
                    * _SpecularColor
                    * pow(max(0,dot(halfA,i.wNormal)),_SpecularNum);

                fixed3 color = UNITY_LIGHTMODEL_AMBIENT.rgb*albedo
                    +lambertColor 
                    +specularColor;
                return fixed4(color,1);
            }
            ENDCG
        }
    }
}
