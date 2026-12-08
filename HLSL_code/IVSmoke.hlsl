float3 rayDir = normalize(-InViewDir);
float3 position = InUVW;
float3 lightDir = normalize(LightDirection);

float sigmaT = SigmaA + SigmaS;

float3 center = float3(0.5, 0.5, 0.5);
float radius = 0.5;

float3 result = float3(0, 0, 0);
float transparency = 1.0;

float DensityScale = 20;

float cosTheta = clamp(dot(-rayDir, lightDir), -1.0, 1.0);

float phase = (1.0 - G * G) /  (4.0 * 3.14159265 * pow(1.0 + G * G - 2.0 * G * cosTheta, 1.5));

float2 pixel = SvPosition.xy; // or Parameters.SvPosition.xy in a UE material node
float jitter = frac(52.9829189 * frac(dot(pixel, float2(0.06711056, 0.00583715))));


// Primary raymarch 
for (int i = 0; i < Steps; i++)
{
    float dist = distance(position, center);

    if (dist > radius)
    {
        position += rayDir * InMarchDistance;
        continue;
    }

    // Sample primary density
    float edge = 1.0 - smoothstep(0.35, radius, dist);

    float noise = InVolumeTex.SampleLevel(
        InVolumeTexSampler, samplePosition, 0
    ).r;

    // Increase contrast in the noise
    float shapedNoise = saturate((noise - 0.25) * 2.0);

    // Give the volume a stronger silhouette
    float density = pow(edge, 0.7) * shapedNoise * DensityScale;

    // light transmitted along camera ray
    float stepT = exp(-density * sigmaT * InMarchDistance);
    float stepOpacity = 1.0 - stepT;

    // Ray-march along the light ray. Store the density values in tau
    float tau = 0.0;
    float3 lightPosition = position;
    for (int j = 0; j < LightSteps; j++)
    {
        lightPosition += lightDir * LightMarchDistance; // move forward
        float lightDist = distance(lightPosition, center); 

        if (lightDist >= radius) 
            break; // not inside sphere, break

        float lightFalloff = 1.0 - smoothstep(0.35, radius, lightDist);

        float lightNoise = InVolumeTex.SampleLevel(
            InVolumeTexSampler, lightPosition, 0
        ).r;

        float shapedLightNoise = saturate((lightNoise - 0.25) * 2.0);

        float lightDensity = pow(lightFalloff, 0.7)
                           * shapedLightNoise
                           * DensityScale;


        tau += lightDensity * LightMarchDistance;
    }

    // Light transmitted along light ray (gets darker as it travels through the volume)
    float lightTransmittance = exp(-tau * sigmaT);

    // Scattering 
    float scatteringWeight = transparency * stepOpacity * (SigmaS / max(sigmaT, 0.0001));
    float3 scattering = LightColor * LightIntensity * lightTransmittance * phase * scatteringWeight;
    result += scattering;

    // Accumulate camera transparency
    transparency *= stepT;

    if (transparency < 0.001)
        break;

    position += rayDir * InMarchDistance;
}

float opacity = 1.0 - transparency;

return float4(result, opacity);












struct smokeOps
{
    float SampleDensity(float3 p)
    {
        float dist = distance(p, float3(0, 0, 0));
        float shape = 1.0 - smoothstep(0.8, 1.0, dist);
        float noise = InVolumeTex.SampleLevel(InVolumeTexSampler, p, 0).r;

        return shape * noise;
    }
};

smokeOps so;

float3 rayDir = normalize(-InViewDir);
float3 position = InUVW;
float3 lightDir = normalize(LightDirection);

float sigmaT = SigmaA + SigmaS;
float3 result = 0;
float transparency = 1.0;

float cosTheta = dot(-rayDir, lightDir);
float phase = (1.0 - G * G) / (4.0 * 3.14159265 * pow(1.0 + G * G - 2.0 * G * cosTheta, 1.5));

for (int i = 0; i < Steps; i++)
{
    float density = so.SampleDensity(position);

    float sampleAttenuation = exp(-InMarchDistance * density * sigmaT);
    transparency *= sampleAttenuation;

    float tau = 0.0;
    float3 lightPosition = position;

    for (int j = 0; j < LightSteps; j++)
    {
        lightPosition += lightDir * LightMarchDistance;

        if (distance(lightPosition, float3(0, 0, 0)) > 1.0)
            break;

        float lightDensity = so.SampleDensity(lightPosition);
        tau += lightDensity * LightMarchDistance;
    }

    float lightTransmittance = exp(-tau * sigmaT);

    float3 scattering = LightColor * LightIntensity * lightTransmittance * phase * SigmaS * density * transparency * InMarchDistance;
    result += scattering;

    if (transparency < 0.001)
        break;

    position += rayDir * InMarchDistance;
}

return result;













float3 rayDir = -InViewDir;
float3 position = InUVW;

float density = 0;
float weight = 0.05;

float3 center = 0;

struct smokeOps
{
    float SampleDensity(float3 p)
    {
        float dist = distance(p, float3(0, 0, 0));
        float shape = 1.0 - smoothstep(0.8, 1.0, dist);
        float noise = InVolumeTex.SampleLevel(InVolumeTexSampler, p, 0).r;
        return shape * noise;
    } 
}; 

smokeOps so;


float3 rayDir = normalize(-InViewDir);
float3 position = InUVW;

float3 lightDir = normalize(LightDirection);

float sigmaT = SigmaA + SigmaS;

float3 result = float3(0, 0, 0);
float transparency = 1.0;

// Henyey-Greenstein phase function
float cosTheta = dot(-rayDir, lightDir);
float phase = (1.0 - G * G) / (4.0 * 3.14159265 * pow(1.0 + G * G - 2.0 * G * cosTheta, 1.5));

for (int i = 0; i < Steps; i++)
{
    // Evaluate primary ray density
    float density = so.SampleDensity(position); 

    // Calculate extinction
    float sampleAttenuation = exp(-InMarchDistance * density * sigmaT);
    transparency *= sampleAttenuation;

    //Secondary light raymarch
    float tau = 0.0;

    float3 lightPosition = position;

    for (int j = 0; j < LightSteps; j++)
    {
        if (distance(lightPosition, float3(0, 0, 0)) > 1.0)
            break;
        
        lightPosition += lightDir * LightMarchDistance;
        float lightDensity = so.SampleDensity(lightPosition);
        tau += lightDensity * LightMarchDistance;
    }

    // How much light survives the smoke
    float lightTransmittance = exp(-tau * sigmaT);


    // Calculate in-scattering
    float3 scattering = LightColor * LightIntensity * lightTransmittance * phase * SigmaS * density * transparency * InMarchDistance;
    result += scattering;

    // Break from the Ray Marching loop when opaque
    if (transparency < 0.001)
        break;

    // Advance primary ray
    position += rayDir * InMarchDistance;
}

return result;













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
















float eval_density(float3 pos)
{ 
    return InVolumeTex.SampleLevel(InVolumeTexSampler, pos, 0).r;
}


vec3 integrate(
    float3 ray_orig, 
    float3 ray_dir, 
    const std::vector<std::unique_ptr<Sphere>>& spheres)
{
    ...

    const float step_size = 0.1;
    float sigma_a = 0.5; // absorption coefficient
    float sigma_s = 0.5; // scattering coefficient
    float sigma_t = sigma_a + sigma_s; // extinction coefficient
    float g = 0; // henyey-greenstein asymetry factor
    uint8_t d = 2; // russian roulette "probability"

    int num_steps = ceil((isect.t1 - isect.t0) / step_size);
    float stride = (isect.t1 - isect.t0) / ns;

    vec3 light_dir{ -0.315798, 0.719361, 0.618702 };
    vec3 light_color{ 20, 20, 20 };

    float transparency = 1; // initialize transmission to 1 (fully transparent)
    vec3 result{ 0 }; // initialize volumetric sphere color to 0

    // The main ray-marching loop (forward, march from t0 to t1)
    for (int n = 0; n < num_steps ; ++n) {
        // Jittering the sample position
        float t = isect.t0 + stride * (n + rand());
        vec3 sample_pos = ray_orig + t * ray_dir;


        // Evaluate the density at the sample location (space varying density)
        float density = eval_density(sample_pos);
        float sample_attenuation = exp(-step_size * density * sigma_t);
        transparency *= sample_attenuation;

        // In-scattering.
        IsectData isect_light_ray;
        if (density > 0 && hit_sphere->intersect(sample_pos, light_dir, isect_light_ray) && isect_light_ray.inside) {
            size_t num_steps_light = ceil(isect_light_ray.t1 / step_size);
            float stide_light = isect_light_ray.t1 / num_steps_light;
            float tau = 0;

            // Ray-march along the light ray. Store the density values in the tau variable.
            for (size_t nl = 0; nl < num_steps_light; ++nl) {
                float t_light = stide_light * (nl + 0.5);
                vec3 light_sample_pos = sample_pos + light_dir * t_light;
                tau += eval_density(light_sample_pos);
            }
            float light_ray_att = exp(-tau * stide_light * sigma_t);
            result += light_color *       // light color
                      light_ray_att *     // light ray transmission value
                      phaseHG(-ray_orig, light_dir, g) * // phase function
                      sigma_s *           // scattering coefficient
                      transparency *      // ray current transmission value
                      stride *            // dx in our Riemann sum
                      density;            // volume density at the sample location
        }

        // Break From the Ray Marching Loop When Opaque, Russian roulette method
        if (transparency < 1e-3) {
            if (rand() > 1.f / d)
                break;
            else
                transparency *= d;
        }
    }

    // combine background color and volumetric sphere color
    return background_color * transparency + result;
}