uniform vec4 uFinal; // exposure, halo, alpha output
uniform vec4 uBackdrop;
out vec4 fragColor;
void main(){
    vec4 a=texture(sTD2DInputs[0],vUV.st);
    vec3 cloud=texture(sTD2DInputs[1],vUV.st).rgb*uFinal.y;
    vec3 x=max(vec3(0.),a.rgb*uFinal.x+cloud);
    // A soft shoulder with a nearly linear toe retains hue in the darks.
    vec3 outRGB=min(x,vec3(.62))+.38*(1.-exp(-max(vec3(0.),x-.62)/.38));
    float alpha=clamp(max(a.a,max(outRGB.r,max(outRGB.g,outRGB.b))),0.,1.);
    if(uFinal.z<.5){
        outRGB+=uBackdrop.rgb*(1.-alpha);
        alpha=1.;
    }
    fragColor=TDOutputSwizzle(vec4(outRGB,alpha));
}
