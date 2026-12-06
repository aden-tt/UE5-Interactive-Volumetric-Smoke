//===============  ===========================

// 2DCircle = length(pos - uv);
// 3DSphere = length(rayOrigin - sphereCenter) - sphereRadius;

float3 rayOrigin = 1.0 - (viewDir - worldPos);
float3 rayStep = viewDir * (-1.0);
float3 lightDirection = normalize(lightPos);

struct sdfShapes
{
	float donut(float3 rayOrigin, float size, float cutout)
	{
		float2 q = float2(length(rayOrigin.xz) - size, rayOrigin.y);
		return length(q) - cutout;
	}
};
sdfShapes sdf;

for(int i = 0; i < 256; i++)
{	
	float dist = sdf.donut(rayOrigin, 50, 25);
	
	if (dist < 0.01)
	{
		float epsilon = 0.001;
		
		float3 normal = normalize(float3(
				sdf.donut(float3(rayOrigin.x + epsilon, rayOrigin.y, rayOrigin.z), 50, 25)
						- sdf.donut(float3(rayOrigin.x - epsilon, rayOrigin.y, rayOrigin.z), 50, 25),
				sdf.donut(float3(rayOrigin.x + epsilon, rayOrigin.y + epsilon, rayOrigin.z), 50, 25)
						- sdf.donut(float3(rayOrigin.x - epsilon, rayOrigin.y - epsilon, rayOrigin.z), 50, 25),
				sdf.donut(float3(rayOrigin.x + epsilon, rayOrigin.y, rayOrigin.z + epsilon), 50, 25)
						- sdf.donut(float3(rayOrigin.x - epsilon, rayOrigin.y, rayOrigin.z), 50, 25)
		));
		
		float3 reflection = reflect(lightDirection, normal);
		float3 viewDirection = normalize(-worldPos - rayOrigin);
		float specular = pow( max(dot(reflection, viewDirection), 0), 16);

		float diffuse = max(dot(normal, lightDirection), 0);
		
		opacityMask = 1; // in the sphere, opaque
		
		float3 sphereColor = float3(1,0,0);
		float3 specularColor = float3(1,1,1);
		
		return (sphereColor * diffuse) + (specular * specularColor); 
	}
		
	rayOrigin += rayStep; // march forward
}

// ray did not enter sphere
opacityMask = 0; 
return float3(0,0,0);

