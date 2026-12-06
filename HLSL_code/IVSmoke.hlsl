// Raymarch through the volume and accumulate density

float3 rayDir = -InViewDir;
float3 position = InUVW; 
float4 density = 0;
float weight = 0.05;

for(int i = 0; i <Steps; i++)
{
    float4 volumeSample = InVolumeTex.SampleLevel(InVolumeTexSampler, position, 0)
    density += volumeSample * weight;
    
    position += rayDir * InMarchDistance; 
}

return density; 