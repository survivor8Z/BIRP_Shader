Shader "Unlit/Book"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _BackTex("BackTex", 2D) = ""{}
        _AngleProgress("_AngleProgress", Range(0,180)) = 0
        _WeightX("WeightX", Range(0,1)) = 0
        _WeightY("WeightY", Range(0,1)) = 0
        _WaveLength("WaveLength", Range(0,3))= 0
        _MoveDis("MoveDis", Float) = 0
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        Cull Off
        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma target 3.0

            #include "UnityCG.cginc"

           //正面纹理
            sampler2D _MainTex;
            //背面纹理
            sampler2D _BackTex;
            //翻页进度 0~180度的角度
            float _AngleProgress;
            //x轴收缩权重
            fixed _WeightX;
            //Y轴弯曲权重
            fixed _WeightY;
            //波长
            float _WaveLength;
            //平移距离
            float _MoveDis;

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };

            v2f vert (appdata_base v)
            {
                v2f o;
                float s,c;
                sincos(radians(_AngleProgress),s,c);
                float4x4 rotationM={c,-s,0,0,
                                    s,c, 0,0,
                                    0,0, 1,0,
                                    0,0, 0,1};
                v.vertex+=float4(_MoveDis,0,0,0);

                float weight = 1 -abs(90-_AngleProgress)/90;
                v.vertex.y +=sin(v.vertex.x*_WaveLength)*weight*_WeightY;
                v.vertex.x -=v.vertex.x*weight*_WeightX;

                float4 pos = mul(rotationM,v.vertex);
                pos-=float4(_MoveDis,0,0,0);
                o.vertex=UnityObjectToClipPos(pos);
                o.uv = v.texcoord;
                return o;
            }

            fixed4 frag (v2f i,fixed face:VFACE) : SV_Target
            {
                fixed3 color = face>0? tex2D(_MainTex,i.uv):tex2D(_BackTex,i.uv);
                return fixed4(color,1);
            }
            ENDCG
        }
    }
}
