uniform vec4 uKnee;
out vec4 fragColor;
void main(){
    vec3 src=texture(sTD2DInputs[0],vUV.st).rgb*uKnee.y;
    float l=dot(src,vec3(.23,.65,.12));
    // Soft threshold keeps mid-tones dark while hot veins scatter into the surrounding air.
    float k=smoothstep(.56*uKnee.x,uKnee.x+.28,l);
    fragColor=TDOutputSwizzle(vec4(src*k,1.));
}
