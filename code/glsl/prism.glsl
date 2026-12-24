// PRISM BLOOM   |   glass skin + internal filaments
// The second copy prefixed with #define CORE_PASS accumulates light along the view ray.
// Object coordinates are centered by the SOP stage. No texture coordinates required.
uniform vec4 uClock;    // local seconds, look, main progress, mode
uniform vec4 uBand;     // width, feather, light, turbulence
uniform vec4 uWaves;    // phase, count, gain, width
uniform vec4 uSize;
uniform vec4 uAxis;     // unit direction, half range
uniform vec4 uGlass;    // transmission, roughness, lens distortion, reflection
uniform vec4 uThread;   // scale, strand thickness, glint, motion
uniform vec4 uSkin;     // rim, pigment, undulation, warp
uniform vec4 uTint, uEdge, uSpark;
#ifdef TD_VERTEX_SHADER
out PrismVert { vec3 pos; vec3 world; vec3 normal; flat int cam; } v;
void main(){
    vec3 p = TDPos();
    v.pos = p;
    // Deliberately subtle, rooted near the lower end. Zero disables displacement.
    float a = uClock.x * 0.52359878;
    p.xz += uSkin.z * pow(clamp(0.5*p.y+0.50,0.,1.),2.) *
        vec2(sin(a+2.9*p.y+3.*p.z),cos(a+3.5*p.x-1.4*p.y));
    vec4 w=TDDeform(p);
    v.world=w.xyz;
    v.normal=TDDeformNorm(TDNormal());
    v.cam=TDCameraIndex();
    gl_Position=TDWorldToProj(w);
#ifdef TD_PICKING_ACTIVE
    TDWritePickingValues();
#endif
}
#endif
#ifdef TD_PIXEL_SHADER
in PrismVert { vec3 pos; vec3 world; vec3 normal; flat int cam; } v;
layout(location=0) out vec4 fragColor;
#ifndef CORE_PASS
uniform sampler2D sInside;
#endif
const float TAU=6.283185307;
float Sat(float x){ return clamp(x,0.,1.); }
float G(float x){return exp2(-x*x);}
float S(vec3 p){return TDSimplexNoise(p);}
float Card(vec3 ray,vec3 aim,vec3 size) {
    vec3 u=(ray-normalize(aim))/size;
    return exp2(-dot(u,u));
}
vec2 Filament(float n,float width) {
    float aa=clamp(fwidth(n)*.47,.0001,.12);
    float d=abs(n);
    float thin=G(d/(width+aa))*width/(width+0.28*aa);
    return vec2(thin,G(d/(width*4.+aa))*.50);
}
void main(){
    TDCheckDiscard();
    vec3 pos=v.pos;
    vec3 eye=normalize(uTDMats[v.cam].camInverse[3].xyz-v.world);
    vec3 n=v.normal;
    if(dot(n,n)<.0001)n=cross(dFdx(v.world),dFdy(v.world));
    n=normalize(n);
    if(dot(n,eye)<0.)n=-n;
    float mu=Sat(dot(n,eye)), fr=pow(1.-mu,2.2);
    float indigo=1.-step(.5,uClock.y), amber=1.-step(.49,abs(uClock.y-1.));
    float frost=1.-indigo-amber;
    float time=uClock.x*uThread.w;
    vec2 ang=radians(uAxis.xy);
    vec3 axis=vec3(sin(ang.x)*cos(ang.y),cos(ang.x)*cos(ang.y),sin(ang.y));
    float h=.5+dot(pos,axis)/max(.002,dot(abs(axis),uSize.xyz));
    vec3 q=pos*vec3(3.7,2.2,3.7);
    vec3 flow=vec3(S(q+2.4),S(q.yzx-4.63),S(q.zxy+7.52));
    float d=h+flow.y*uBand.w-uClock.z;
    float reveal=1.-smoothstep(-uBand.y,uBand.y,d);
    float edge=G(d/(.18*uBand.x+.003));
    float belt=G(d/(.60*uBand.x+.001));
    float exposed=(uClock.w<.5)?reveal:1.;
    float beam=(uClock.w>1.5)?0.:uBand.z*(.77*edge+.45*belt);
    float skew=.089*S(pos*vec3(2.1,.68,2.1)+4.03)+.032*flow.z;
    float wave=fract((h+skew)*uWaves.y-uWaves.x+.5)-.5;
    float pulse=uWaves.z*(G(wave/uWaves.w)+.45*G(wave/(.34*uWaves.w)));
    float anima=.5+.5*cos(TAU*(uWaves.x-.75*h))*min(1.,uWaves.z);
    float base=exposed+(.135+.08*anima)*(1.-exposed);
    // Anisotropic 3D level sets curve around the geometry and fork at intersections.
    vec3 crd=pos*vec3(1.91,.62,1.91)*uThread.x+uSkin.w*.58*flow;
    crd.y-=time*.21;
    crd.xz+=.14*uSkin.w*vec2(S(crd*.69),S(crd.zxy*1.36+1.86));
    float a=S(crd+vec3(2.,-7.3,1.4));
    float b=S(crd*1.62+vec3(-1.,3.2,1.6));
    float c=S(crd*.62+vec3(3.2,2.2,4.));
    vec2 lines=Filament(a+.24*b,uThread.y*.46);
    lines+=.65*Filament(b+.27*c,uThread.y*.34)*smoothstep(-.08,.13,-a);
    float spots=G(c*5.)*(.32+1.4*G(b*7.));
    float fil=(lines.x+.10*lines.y);
    float flash=(.058+.64*spots+.82*pulse+.5*beam)*(.07+.93*smoothstep(-.34,.42,c+.41*b));
    float light=uThread.z*fil*flash*(exposed+.006)*(1.+1.35*amber+.65*indigo);
    float twig=S(crd*vec3(1.9,1.53,1.9)+17.3);
    vec2 fine=Filament(twig+.24*a,uThread.y*.45);
    float vein=fine.x*smoothstep(-.1,.42,b)*G((a-.12)*2.8);
    light+=uThread.z*(.56+amber)*vein*(.5+.75*pulse)*exposed;
    float center=exp2(-dot(pos.xy*vec2(1.7,1.45)-vec2(0.,.14),pos.xy*vec2(1.7,1.45)-vec2(0.,.14)));
    vec3 fire=uSpark.rgb;
    vec3 cold=uEdge.rgb;
    vec3 ink=uTint.rgb;
    float hot=base*(.39+.63*center+.19*flow.x+.15*flow.z+.16*anima);
    float focus=.17+.83*center;
    light*=.27+.77*center+.24*amber+.50*indigo;
    hot*=.71+.29*center+.18*amber+.17*indigo;
    float back=Sat(.6-.65*n.y);
#ifdef CORE_PASS
    // Sum every shell. Alpha counts interfaces, independently of draw order.
    vec3 inner=ink*uSkin.y*hot*(.25+.28*back+.08*pulse)+cold*hot*.085*(1.+a);
    inner+=fire*light*.53+(.035+.09*pulse)*cold*lines.y*exposed;
    fragColor=TDOutputSwizzle(vec4(inner,1.));
#else
    vec3 N=normalize(n+(.018+.065*uSkin.w)*flow+uSkin.w*.028*vec3(a,b,c));
    vec3 ray=reflect(-eye,N);
    float soft=.38+uGlass.y*1.55;
    float horiz=Card(ray,vec3(-.18,.9,-.26),vec3(.85,.15*soft,.29*soft));
    float loft=Card(ray,vec3(.68,.78,.5),vec3(.31*soft,.12*soft,.4));
    float strip=Card(ray,vec3(-.92,.15,.29),vec3(.22,.69,.048*soft))
               +.68*Card(ray,vec3(.82,.1,-.33),vec3(.22,.8,.066*soft));
    float key=Card(ray,vec3(.33,.72,.72),vec3(.13,.078,.18)*soft);
    float sheen=Card(ray,vec3(-.69,.58,-.45),vec3(.32,.62,.38)*soft)
               +Card(ray,vec3(.9,.2,.3),vec3(.24,.45,.25)*soft);
    float glints=key+.52*loft+.23*horiz+.4*strip;
    float env=.66*sheen+.56*horiz+.45*strip;
    vec2 dims=vec2(textureSize(sInside,0));
    vec2 uv=gl_FragCoord.xy/dims;
    vec2 bend=(n.xy*.72+flow.xy*.29)*uGlass.z*vec2(dims.y/dims.x,1.);
    vec4 inner=mix(texture(sInside,uv),texture(sInside,uv-bend),.76);
    float depth=max(1.,inner.a);
    vec3 diffused=inner.rgb/(1.16+pow(depth,.78))*(.98+.5*center);
    float zlight=.68+.32*Sat(.5+.5*pos.z);
    float fac=.55+.23*mu+.18*back+.21*a+.22*b+.16*flow.x+.22*anima;
    vec3 body=ink*uSkin.y*hot*fac*zlight*(.91+.25*pulse);
    body+=cold*(.05+.17*pow(1.-mu,1.3))*(.35+.50*center+.26*a)*base;
    vec3 glass=mix(body,.41*body+diffused*.86,uGlass.x);
    glass*=1.-.34*amber;
    glass+=cold*uSkin.x*(.075+.41*fr)*(.54+.52*flow.x+.29*n.y+.14*pulse)*base;
    // Two dim, elongated reflection cards wrap the lateral contours.
    float lobe=G((ray.z-.35*ray.y+.21)/(.22*soft))+G((ray.z+.23*ray.y-.46)/(.089*soft));
    float shade=G((n.x+.12*flow.y-.31)/.22);
    glass*=1.-(.16+.32*amber)*shade;
    float orange=G((ray.x+ray.y*.44+.24)/(.16*soft));
    glass+=amber*vec3(.59,.235,.047)*(.20+.80*focus)*(.31+.41*flow.x+.32*b)*orange*base*uGlass.w;
    glass+=cold*(.11+.25*amber)*lobe*base*max(.0,.36+flow.y+.28*c)*uGlass.w;
    glass+=uGlass.w*(cold*env*(.36+.34*amber)+fire*glints*(.52+.63*pulse+.34*anima)/(soft+.1))*(.07+.93*base)*(.42+.58*center+.36*amber+.18*indigo);
    glass+=light*fire;
    float spark=G(a*15.)*G((c+.06)*17.)*G(b*4.);
    glass+=fire*spark*uThread.z*(.45+1.85*pulse)*base;
    glass+=cold*pow(fr,2.)*uSkin.x*(.22+.18*pulse)*(.6+.38*flow.z)*base;
    glass+=cold*base*amber*sheen*.11*uGlass.w;
    glass+=indigo*cold*base*env*.16*uGlass.w;
    float ribs=(.5+.5*cos(483.*pos.y+6.*a+3.*flow.z));
    glass+=cold*base*G((n.x-.47)/.3)*(.009+.03*indigo+.021*frost)*ribs;
    glass+=cold*base*pulse*(.009+.087*spots+.14*fr+.084*lines.y);
    glass+=beam*(fire*(.16+.39*fil+.20*glints)+cold*(.18+.14*fr));
    glass+=indigo*(1.-exposed)*vec3(.017,.005,.044)*(.65+.4*back);
    glass+=indigo*exposed*(vec3(.16,.20,.17)+.26*cold*G(b*7.))*(1.-center)*uSkin.y;
    glass+=indigo*(1.-exposed)*uGlass.w*cold*(.26*glints+.16*env)*(.62+.35*flow.y);
    fragColor=TDOutputSwizzle(vec4(max(glass,vec3(0.)),1.));
#endif
}
#endif
