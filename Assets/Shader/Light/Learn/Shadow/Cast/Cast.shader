Shader "Unlit/Cast"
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
            #pragma multi_compile_fwdbase
            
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

                float3 halfDir = normalize(lightDir+viewDir);

                fixed3 color = _LightColor0.rgb * _SpecularColor.rgb*pow(max(0,dot(halfDir,wNormal)),_SpecularNum);
                
                return color;
            }

            fixed3 getLambert(float3 wNormal){
                float3 lightDir = normalize(_WorldSpaceLightPos0.xyz);
                fixed3 color = _LightColor0.rgb * _MainColor.rgb * (dot(wNormal, lightDir) * 0.5 + 0.5);
                return color;
            }

            fixed4 frag(v2f i):SV_Target
            {
                float3 normal = normalize(i.wNormal);
                float3 ambient = UNITY_LIGHTMODEL_AMBIENT * _MainColor.rgb;
                float3 diffuse = getLambert(normal);
                float3 specular = getSpecular(normal, i.wPos);
                float3 color = ambient + diffuse + specular;
                return fixed4(color, 1);
            }
            
            ENDCG
        }

        Pass
        {
            Tags{"LightMode" = "ForwardAdd"}
            Blend One One
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fwdadd
            
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            #include "AutoLight.cginc"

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

            fixed4 frag(v2f i) : SV_Target
            {
                fixed3 worldNormal = normalize(i.wNormal);

                #if defined(_DIRECTIONAL_lIGHT)
                    fixed3 worldLightDir = normalize(_WorldSpaceLightPos0);
                #else
                    fixed3 worldLightDir = normalize(_WorldSpaceLightPos0.xyz - i.wPos);
                #endif

                fixed3 diffuse = _LightColor0.rgb*_MainColor.rgb*max(0,dot(worldNormal,worldLightDir));

                fixed3 viewDir = normalize(_WorldSpaceCameraPos.xyz-i.wPos);
                fixed3 halfA = normalize(viewDir+worldLightDir);
                fixed3 specular = _LightColor0.rgb*_SpecularColor*pow(max(0,dot(worldNormal,halfA)),_SpecularNum);

                #ifdef USING_DIRECTIONAL_LIGHT
                    fixed atten = 1;
                #else
                    #if defined(POINT)
                        float3 lightCoord = mul(unity_WorldToLight,float4(i.wPos,1)).xyz;
                        fixed atten = tex2D(_LightTexture0,dot(lightCoord,lightCoord).xx).UNITY_ATTEN_CHANNEL;
                
                    #elif defined(SPOT)
                        float3 lightCoord = mul(unity_WorldToLight,float4(i.wPos,1)).xyz;
                        fixed atten = (lightCoord.z>0)
                                       *tex2D(_LightTexture0,lightCoord.xy / lightCoord.w + 0.5).w
                                       *tex2D(_LightTextureB0,dot(lightCoord,lightCoord).xx).UNITY_ATTEN_CHANNEL;
                    #else
                        fixed atten = 1;
                    #endif
                #endif

                return fixed4((diffuse+specular)*atten,1);
            
            }

            ENDCG
        
        }

        //Pass
        //{
        //    Tags{"LightMode"="ShadowCaster"}
        //    CGPROGRAM
        //    #pragma vertex vert
        //    #pragma fragment frag
        //    //  该编译指令时告诉Unity编译器生成多个着色器变体
        //    //  用于支持不同类型的阴影（SM，SSSM等等）
        //    //  可以确保着色器能够在所有可能的阴影投射模式下正确渲染
        //    #pragma multi_compile_shadowcaster
        //    //  其中包含了关键的阴影计算相关的宏
        //    #include "UnityCG.cginc"
        //    struct v2f
        //    {
        //        V2F_SHADOW_CASTER;
        //    };
        //     v2f vert(appdata_base v)
        //    {
        //        v2f data;
        //        TRANSFER_SHADOW_CASTER_NORMALOFFSET(data);
        //        return data;
        //    }

        //    float4 frag(v2f i):SV_Target
        //    {
        //        SHADOW_CASTER_FRAGMENT(i);
        //    }
        //    ENDCG
        
        //}
    }
    Fallback "Specular"
}
