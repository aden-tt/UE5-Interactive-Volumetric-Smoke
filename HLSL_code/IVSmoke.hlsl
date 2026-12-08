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

----------------------

float3 rayDir = -InViewDir;
float3 position = InUVW;

float density = 0;
float weight = 0.05;

float3 center = 0;

for (int i = 0; i < Steps; i++)
{
    // Sphere mask
    float dist = distance(position, center);
    float shape = 1.0 - smoothstep(0.8, 1.0, dist);

    // Sample noise
    float noise = InVolumeTex.SampleLevel(InVolumeTexSampler, position, 0).r;

    // Combine sphere and noise
    density += shape * noise * weight;

    position += rayDir * InMarchDistance;
}

return saturate(density);