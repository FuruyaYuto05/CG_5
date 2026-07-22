#include "Fullscreen.hlsli"

Texture2D<float4> gtexture : register(t0);
SamplerState gSampler : register(s0);
Texture2D<float32_t> gMaskTexture : register(t2);

struct PixelShaderOutput
{
    float4 color : SV_TARGET0;
};

struct Material
{
    float32_t4x4 projectionInverse;
    float32_t dissolveThreshold;
};

ConstantBuffer<Material> gMaterial : register(b0);

PixelShaderOutput main(VertexShaderOutput input)
{
    PixelShaderOutput output;
    float32_t mask = gMaskTexture.Sample(gSampler, input.texcoord);
    if (mask <= gMaterial.dissolveThreshold)
    {
        discard;
    }
    
    static const float32_t kEdgeWidth = 0.03f;
    float32_t edge = 1.0f - smoothstep(
        gMaterial.dissolveThreshold,
        gMaterial.dissolveThreshold + kEdgeWidth,
        mask);
    output.color = gtexture.Sample(gSampler, input.texcoord);
    
    output.color.rgb += edge * float32_t3(1.0f, 0.4f, 0.3f);
    return output;
}
