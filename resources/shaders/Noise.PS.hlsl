#include "Fullscreen.hlsli"

Texture2D<float4> gtexture : register(t0);
SamplerState gSampler : register(s0);

struct Material
{
    float32_t4x4 projectionInverse;
    float32_t dissolveThreshold;
    float32_t time;
    float32_t noiseStrength;
};

ConstantBuffer<Material> gMaterial : register(b0);

struct PixelShaderOutput
{
    float4 color : SV_TARGET0;
};

float32_t random2dTo1d(float32_t2 value)
{
    float32_t random = dot(value, float32_t2(12.9898f, 78.233f));
    return frac(sin(random) * 43758.5453f);
}

PixelShaderOutput main(VertexShaderOutput input)
{
    float32_t random = random2dTo1d(input.texcoord + gMaterial.time);
    float32_t4 sourceColor = gtexture.Sample(gSampler, input.texcoord);
    float32_t4 noiseColor = sourceColor * float32_t4(
        random, random, random, 1.0f);

    PixelShaderOutput output;
    output.color = lerp(sourceColor, noiseColor, gMaterial.noiseStrength);
    output.color.a = 1.0f;
    return output;
}
