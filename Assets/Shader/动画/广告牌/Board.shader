Shader "Unlit/Board"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _Color("Color", Color) = (1,1,1,1)
        //用于控制垂直广告牌和全向广告牌的变化
        _VerticalBillboarding("VerticalBillboarding", Range(0,1)) = 1
    }
    SubShader
    {
        Tags { "RenderType"="Transparent" "Queue"="Transparent" "IgnoreProjector"="True" "DisableBatching"="True" }
        

        Pass
        {
            ZWrite Off
            Blend SrcAlpha OneMinusSrcAlpha
            Cull Off

            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            fixed4 _Color;
            float _VerticalBillboarding;

            v2f vert (appdata_base v)
            {
                v2f o;
                float3 center = float3(0,0,0);
                float4 oCameraPos = mul(unity_WorldToObject,float4(_WorldSpaceCameraPos,1));
                float3 oZ = normalize(oCameraPos - center);
                oZ.y*=_VerticalBillboarding;
                oZ = normalize(oZ);
                float3 oldY = oZ.y>0.99 ? float3(0,0,1):float3(0,1,0);
                float3 oX = normalize(cross(oZ,oldY));
                float3 oY = cross(oX,oZ);

                float3 centerOffset = v.vertex.xyz - center;
                float3 newVertexPos = center 
                                    + oX*centerOffset.x
                                    + oY*centerOffset.y
                                    + oZ*centerOffset.z;
                o.vertex = UnityObjectToClipPos(newVertexPos);
                
                o.uv = _MainTex_ST.xy * v.texcoord.xy +_MainTex_ST.zw;
                
                return o;

            }

            fixed4 frag (v2f i) : SV_Target
            {
                float4 color = tex2D(_MainTex,i.uv);
                color.rgb*= _Color.rgb;
                return color;
            }
            ENDCG
        }
    }
}
