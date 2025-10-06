Shader "Unlit/Mask_"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "" {}
        _MainColor("MainColor",Color) = (1,1,1,1)

        _BumpMap("BumpMap",2D)=""{}
        _BumpScale("BumpScale",Range(0,1))=1

        _SpecularColor("SpecularColor",Color)=(1,1,1,1)
        _SpecularNum("SpecularNum",Range(0,20))=15

         _SpecularMask("SpecularMask", 2D) = ""{}
        _SpecularScale("SpecularScale", Float) = 1
    }
    SubShader
    {
        Pass
        {
            Tags{"LightMode"="ForwardBase"}
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            #include "Lighting.cginc"

            float4 _MainColor;//漫反射颜色
            sampler2D _MainTex;//颜色纹理
            float4 _MainTex_ST;//颜色纹理的缩放和平移
            sampler2D _BumpMap;//法线纹理
            float4 _BumpMap_ST;//法线纹理的缩放和平移
            float _BumpScale;//凹凸程度
            float4 _SpecularColor;//高光颜色
            fixed _SpecularNum;//光泽度
            sampler2D _SpecularMask;
            fixed _SpecularScale;


            struct v2f
            {
                float4 pos:SV_POSITION;
                float4 uv:TEXCOORD0;
                float3 lightDir:TEXCOORD1;
                float3 viewDir:TEXCOORD2;
            };

            v2f vert (appdata_full v)
            {
                v2f data;
                data.pos = UnityObjectToClipPos(v.vertex);
                
                data.uv.xy = v.texcoord.xy*_MainTex_ST.xy 
                + _MainTex_ST.zw;
                data.uv.zw =v.texcoord.xy*_BumpMap_ST.xy
                +_BumpMap_ST.zw;

                float3 binormal = cross(normalize(v.tangent)
                ,normalize(v.normal))*v.tangent.w;

                float3x3 transform = float3x3(v.tangent.xyz,
                                              binormal,
                                              v.normal);
                data.lightDir = mul(transform,ObjSpaceLightDir(v.vertex));
                
                data.viewDir = mul(transform,ObjSpaceViewDir(v.vertex));

                return data;
            }

            fixed4 frag (v2f i) : SV_Target
            {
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

                fixed specularMaskNum = tex2D(_SpecularMask,i.uv.xy)*_SpecularScale;

                fixed3 specularColor = _LightColor0.rgb
                    *_SpecularColor.rgb
                    *pow(max(0,dot(tangentNormal,halfA)),_SpecularNum)
                    *specularMaskNum;

                fixed3 color = UNITY_LIGHTMODEL_AMBIENT.rgb*albedo
                +lambertColor
                +specularColor;

                return fixed4(color.rgb,1);



            }
            ENDCG
        }
    }
}
