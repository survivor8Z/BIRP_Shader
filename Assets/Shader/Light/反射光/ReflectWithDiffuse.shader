Shader "Unlit/ReflectWithDiffuse"
{
    Properties
    {
        _Color("Color",Color)=(1,1,1,1)
        _ReflectColor("ReflectColor",Color)=(1,1,1,1)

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
            #include "AutoLight.cginc"

            float4 _Color;
            samplerCUBE _Cube;
            float _Reflectivity;

            struct v2f
            {
                float4 pos:SV_POSITION;
                float3 wNormal:NORMAL;
                float3 wPos:TEXCOORD0;
                float3 worldRef1:TEXCOORD1;

                SHADOW_COORDS(2)
            };

            v2f vert (appdata_base v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                float3 worldNormal = UnityObjectToWorldNormal(v.normal);
                float3 worldPos = mul(unity_ObjectToWorld,v.vertex);
                float3 worldViewDir = UnityWorldSpaceViewDir(worldPos);
                o.worldRef1 = reflect(-worldViewDir,worldNormal);

                TRANSFER_SHADOW(o);
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed3 worldLightDir = normalize(UnityWorldSpaceLightDir(i.wPos));
                fixed3 diffuse = _Color.rgb*_LightColor0.rgb*max(0,dot(i.wNormal,worldLightDir));
                fixed3 cubemapColor = texCUBE(_Cube,i.worldRef1);

                UNITY_LIGHT_ATTENUATION(atten,i,i.wPos);

                fixed3 color = UNITY_LIGHTMODEL_AMBIENT.rgb +lerp(diffuse,cubemapColor,_Reflectivity)*atten; 
                return fixed4(color,1);
            }
            ENDCG
        }
    }
}
