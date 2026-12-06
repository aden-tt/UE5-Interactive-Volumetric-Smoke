float3 rayStep = viewDir * -1;
float4 inputTex = Texture2DSample(texObject, texObjectSampler, uv);
float marchDistance = 0.05;

for(int i = 0; i <25; i++)
{
    // check if alpha is black, then show color
    if(inputTex.r < 0.1 && inputTex.g < 0.1 && inputTex.b < 0.1)
        return float3(i,0,0);
    
    uv += rayStep * marchDistance; 
    
    inputTex = Texture2DSample(texObject, texObjectSampler, uv.xy);
}

return inputTex;