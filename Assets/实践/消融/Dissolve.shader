Shader "Unlit/Dissolve"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "" {}
        _MainColor("MainColor",Color) = (1,1,1,1)

        _BumpMap("BumpMap",2D)=""{}
        _BumpScale("BumpScale",Range(0,1))=1

        _SpecularColor("SpecularColor",Color)=(1,1,1,1)
        _SpecularNum("SpecularNum",Range(0,20))=15

        _Noise("Noise",2D)=""{}
        _Gradient("Gradient",2D)=""{}
        _Dissolve("Disolve",Range(0,1))=0
        _Range("Range",Range(0,1))=0
    }
    SubShader
    {
        Pass
        {
            Tags{"LightMode"="ForwardBase"}
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fwdbase
            #include "UnityCG.cginc"
            #include "Lighting.cginc"
            #include "AutoLight.cginc"

            float4 _MainColor;//漫反射颜色
            sampler2D _MainTex;//颜色纹理
            float4 _MainTex_ST;//颜色纹理的缩放和平移
            sampler2D _BumpMap;//法线纹理
            float4 _BumpMap_ST;//法线纹理的缩放和平移
            float _BumpScale;//凹凸程度
            float4 _SpecularColor;//高光颜色
            fixed _SpecularNum;//光泽度
            sampler2D _Noise;
            float4 _Noise_ST;
            sampler2D _Gradient;
            float _Dissolve;
            float _Range;

            struct v2f
            {
                float4 pos:SV_POSITION;
                float4 uv:TEXCOORD0;
                float3 lightDir:TEXCOORD1;
                float3 viewDir:TEXCOORD2;

                float2 noiseUV:TEXCOORD3;
                float3 worldPos:TEXCOORD4;
                SHADOW_COORDS(5)
            };

            v2f vert (appdata_full v)
            {
                v2f data;
                data.pos = UnityObjectToClipPos(v.vertex);
                
                data.uv.xy = v.texcoord.xy*_MainTex_ST.xy 
                + _MainTex_ST.zw;
                data.uv.zw =v.texcoord.xy*_BumpMap_ST.xy
                +_BumpMap_ST.zw;
                data.noiseUV = v.texcoord.xy*_Noise_ST.xy
                +_Noise_ST.zw;

                float3 binormal = cross(normalize(v.tangent)
                ,normalize(v.normal))*v.tangent.w;

                float3x3 transform = float3x3(v.tangent.xyz,
                                              binormal,
                                              v.normal);
                data.lightDir = mul(transform,ObjSpaceLightDir(v.vertex));
                
                data.viewDir = mul(transform,ObjSpaceViewDir(v.vertex));

                TRANSFER_SHADOW(data);
                return data;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed3 noiseColor = tex2D(_Noise,i.noiseUV);
                clip(_Dissolve==1?-1:noiseColor.r - _Dissolve);

                float4 packedNormal = tex2D(_BumpMap,i.uv.zw);
                float3 tangentNormal = UnpackNormal(packedNormal);

                tangentNormal*=_BumpScale;

                fixed3 albedo = tex2D(_MainTex ,i.uv.xy)
                *_MainColor.rgb;


                fixed3 lambertColor = _LightColor0.rgb
                *albedo.rgb
                *max(0,dot(tangentNormal,normalize(i.lightDir)));

                float3 halfA = normalize(normalize(i.viewDir)
                +normalize(i.lightDir));

                fixed3 specularColor = _LightColor0.rgb
                    *_SpecularColor.rgb
                    *pow(max(0,dot(tangentNormal,halfA)),_SpecularNum);

                UNITY_LIGHT_ATTENUATION(atten, i, i.worldPos);

                fixed3 color = UNITY_LIGHTMODEL_AMBIENT.rgb*albedo
                +lambertColor*atten
                +specularColor;

                fixed value = 1 - smoothstep(0,_Range,noiseColor.r - _Dissolve);
                fixed3 gradientColor = tex2D(_Gradient,fixed2(value,0.5));
                fixed3 finalColor = lerp(color,gradientColor,value * step(0.00001,_Dissolve));

                return fixed4(finalColor,1);
            }
            ENDCG
        }
        Pass
        {
            Tags{"LightMode"="ShadowCaster"}
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            //  该编译指令时告诉Unity编译器生成多个着色器变体
            //  用于支持不同类型的阴影（SM，SSSM等等）
            //  可以确保着色器能够在所有可能的阴影投射模式下正确渲染
            #pragma multi_compile_shadowcaster
            //  其中包含了关键的阴影计算相关的宏
            #include "UnityCG.cginc"

            sampler2D _Noise;
            float4 _Noise_ST;
            float _Dissolve;

            struct v2f
            {
                float2 noiseUV:TEXCOORD0;
                V2F_SHADOW_CASTER;
            };
             v2f vert(appdata_base v)
            {
                v2f data;
                data.noiseUV = v.texcoord.xy*_Noise_ST.xy
                +_Noise_ST.zw;
                TRANSFER_SHADOW_CASTER_NORMALOFFSET(data);
                return data;
            }

            float4 frag(v2f i):SV_Target
            {
                fixed3 noiseColor = tex2D(_Noise,i.noiseUV);

                clip(_Dissolve==1?-1:noiseColor.r - _Dissolve);
                SHADOW_CASTER_FRAGMENT(i);
            }
            ENDCG
        
        }
    }
}
