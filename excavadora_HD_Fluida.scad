// Excavadora IoT | unidades: mm | X adelante, Y izquierda, Z arriba
// Cambia pieza para exportar un componente en coordenadas locales.
/* [Exportacion] */
pieza = "ensamble"; // [ensamble,chasis,oruga_izquierda,oruga_derecha,plataforma,cabina,brazo_principal,brazo_secundario,cucharon,piston_cuerpo,piston_vastago,foco_carcasa,foco_lente]
/* [Demostracion] */
demo = "ciclo_completo"; // [manual,desplazamiento,plataforma,articulaciones,excavacion,ciclo_completo]
mostrar_estado = false;
/* [Articulaciones] */
giro_cabina = 0; // [-180:1:180]
angulo_principal = 42; // [15:1:75]
angulo_secundario = -72; // [-110:1:-20]
angulo_cucharon = -25; // [-70:1:50]
/* [Foco] */
foco_encendido = false;
foco_x = -34;
foco_y = -30;
foco_z = 42;
/* [Dimensiones] */
largo_oruga = 146;
ancho_oruga = 23;
radio_oruga = 18;
separacion_orugas = 74;
largo_pluma = 119;
largo_balancin = 89;
ancho_cucharon = 48;
/* [Calidad visual] */
modo = "balanced"; // [performance,balanced,hd,ultra]
detalles = true;
/* [Motor de animaciones] */
interpolacion = "smootherstep"; // [lineal,smoothstep,smootherstep]
movimientos_simultaneos = true;
velocidad_animacion = 1.0; // [0.25:0.25:3]
mostrar_suelo = false;
/* [Hidden] */
$fn = modo=="performance"?16:modo=="balanced"?24:modo=="hd"?48:96;
detalle_activo = detalles && (pieza!="ensamble" || modo!="performance");
oro = [0.95,0.63,0.035]; negro=[0.07,0.075,0.08]; acero=[0.56,0.58,0.6]; vidrio=[0.18,0.37,0.48,0.75];
base_torre=[0,0,46]; pivote_pluma=[36,0,24];
// ================================================================
// MOTOR DE MOVIMIENTOS: estado [x,y,rumbo,torre,pluma,balancin,cucharon,foco]
// Distancias en mm, angulos en grados, duraciones en segundos.
// ================================================================
function estado_inicial() = [0,0,0,giro_cabina,angulo_principal,
                            angulo_secundario,angulo_cucharon,foco_encendido?1:0];
function limitar(v,lo,hi) = min(hi,max(lo,v));
function poner(e,i,v) = [for(j=[0:len(e)-1]) j==i?v:e[j]];
function trasladar(e,d) = poner(poner(e,0,e[0]+d*cos(e[2])),1,e[1]+d*sin(e[2]));
// Una llamada produce la pose FINAL del movimiento respecto a la pose anterior.
function movimiento(e, comando, cantidad=0) =
    comando=="AVANZAR" ? trasladar(e,abs(cantidad)) :
    comando=="RETROCEDER" ? trasladar(e,-abs(cantidad)) :
    comando=="GIRAR_IZQUIERDA" ? poner(e,2,e[2]+abs(cantidad)) :
    comando=="GIRAR_DERECHA" ? poner(e,2,e[2]-abs(cantidad)) :
    comando=="CABINA_IZQUIERDA" ? poner(e,3,limitar(e[3]+abs(cantidad),-180,180)) :
    comando=="CABINA_DERECHA" ? poner(e,3,limitar(e[3]-abs(cantidad),-180,180)) :
    comando=="ELEVAR_BRAZO" ? poner(e,4,limitar(e[4]+abs(cantidad),15,75)) :
    comando=="BAJAR_BRAZO" ? poner(e,4,limitar(e[4]-abs(cantidad),15,75)) :
    comando=="EXTENDER_BRAZO" ? poner(e,5,limitar(e[5]+abs(cantidad),-110,-20)) :
    comando=="RECOGER_BRAZO" ? poner(e,5,limitar(e[5]-abs(cantidad),-110,-20)) :
    comando=="ABRIR_CUCHARON" ? poner(e,6,limitar(e[6]+abs(cantidad),-70,50)) :
    comando=="CERRAR_CUCHARON" ? poner(e,6,limitar(e[6]-abs(cantidad),-70,50)) :
    comando=="ENCENDER_FOCO" ? poner(e,7,1) :
    comando=="APAGAR_FOCO" ? poner(e,7,0) :
    comando=="STOP" ? e :
    assert(false,str("Comando desconocido: ",comando)) e;

// Cada fila: [comando, cantidad (mm o grados), duracion (s)].
// Estas secuencias parten de la pose manual predeterminada.
function demo_desplazamiento() = [
 ["AVANZAR",75,2], ["GIRAR_IZQUIERDA",45,1.5], ["AVANZAR",45,1.5],
 ["RETROCEDER",45,1.5], ["GIRAR_DERECHA",45,1.5], ["RETROCEDER",75,2]];
function demo_plataforma() = [
 ["ENCENDER_FOCO",0,.4], ["CABINA_IZQUIERDA",65,2], ["CABINA_DERECHA",130,4],
 ["CABINA_IZQUIERDA",65,2], ["APAGAR_FOCO",0,.4]];
function demo_articulaciones() = [
 ["ELEVAR_BRAZO",20,2], ["EXTENDER_BRAZO",22,2], ["ABRIR_CUCHARON",35,1.5],
 ["CERRAR_CUCHARON",35,1.5], ["RECOGER_BRAZO",22,2], ["BAJAR_BRAZO",20,2]];
function demo_excavacion() = [
 ["ENCENDER_FOCO",0,.4], ["EXTENDER_BRAZO",27,1.5], ["BAJAR_BRAZO",15,1.5],
 ["CERRAR_CUCHARON",15,1.4], ["RECOGER_BRAZO",27,1.5], ["ELEVAR_BRAZO",35,2],
 ["CABINA_IZQUIERDA",70,2], ["ABRIR_CUCHARON",35,1.5], ["STOP",0,.5],
 ["CERRAR_CUCHARON",20,1.4], ["CABINA_DERECHA",70,2], ["BAJAR_BRAZO",20,1.8],
 ["APAGAR_FOCO",0,.4]];
// Bloques paralelos: [lista de [comando,cantidad], 0, duracion].
// Usar comandos de articulaciones distintas en cada bloque.
function demo_coordinada() = [
 [[ ["EXTENDER_BRAZO",27], ["BAJAR_BRAZO",15], ["ENCENDER_FOCO",0] ],0,3],
 [[ ["CERRAR_CUCHARON",15], ["RECOGER_BRAZO",27] ],0,2],
 [[ ["ELEVAR_BRAZO",35], ["CABINA_IZQUIERDA",70] ],0,3],
 ["ABRIR_CUCHARON",35,1.5], ["STOP",0,.5],
 [[ ["CERRAR_CUCHARON",20], ["CABINA_DERECHA",70], ["BAJAR_BRAZO",20] ],0,3],
 ["APAGAR_FOCO",0,.4]];
function destino_bloque(e, comandos, i=0) = i>=len(comandos)?e:
 destino_bloque(movimiento(e,comandos[i][0],comandos[i][1]),comandos,i+1);
function destino_fila(e,f) = is_list(f[0])?destino_bloque(e,f[0]):movimiento(e,f[0],f[1]);
function excavacion_elegida() = movimientos_simultaneos?demo_coordinada():demo_excavacion();
function movimientos(nombre) =
 nombre=="manual" ? [] :
 nombre=="desplazamiento" ? demo_desplazamiento() :
 nombre=="plataforma" ? demo_plataforma() :
 nombre=="articulaciones" ? demo_articulaciones() :
 nombre=="excavacion" ? excavacion_elegida() :
 nombre=="ciclo_completo" ? concat(demo_desplazamiento(),excavacion_elegida(),demo_plataforma()) :
 assert(false,str("Demo desconocida: ",nombre)) [];
function duracion_total(seq,i=0) = i>=len(seq)?0:seq[i][2]+duracion_total(seq,i+1);
// Interpolacion smoothstep, con velocidad cero al inicio y al final.
function suave(u) = let(v=limitar(u,0,1)) interpolacion=="lineal"?v:interpolacion=="smoothstep"?v*v*(3-2*v):v*v*v*(v*(v*6-15)+10);
function interpolar(a,b,u) = [for(i=[0:7]) i==7 ? (u>0?b[i]:a[i]) : a[i]+(b[i]-a[i])*suave(u)];
// Recorre la secuencia acumulando cada movimiento; no reinicia la pose.
function ejecutar(seq, segundos, e=estado_inicial(), i=0) =
 i>=len(seq) ? e :
 let(f=seq[i],d=f[2],destino=destino_fila(e,f))
 assert(d>0,"Duracion debe ser positiva")
 segundos<d ? interpolar(e,destino,segundos/d) : ejecutar(seq,segundos-d,destino,i+1);
secuencia=movimientos(demo);
tiempo_prueba = -1; // Para pruebas CLI: -D tiempo_prueba=0.5 (normalizado).
// $t siempre recorre un ciclo completo. Ajustar Steps al valor sugerido.
// velocidad_animacion modifica la duracion nominal, no la frecuencia del reloj de OpenSCAD.
segundos=(tiempo_prueba<0?$t:limitar(tiempo_prueba,0,1))*duracion_total(secuencia);
fps_objetivo=modo=="performance"?60:modo=="balanced"?30:24;
steps_sugeridos=max(1,round(duracion_total(secuencia)*fps_objetivo/max(.01,velocidad_animacion)));
if(mostrar_estado) echo(fps_objetivo=fps_objetivo,steps_sugeridos=steps_sugeridos);
pose=demo=="manual" ? estado_inicial() : ejecutar(secuencia,segundos);
if(mostrar_estado && pieza=="ensamble") echo(demo=demo,segundos=segundos,pose=pose,duracion=duracion_total(secuencia));
// ================================================================
// GEOMETRIA ORIGINAL
// ================================================================
module caja_redondeada(d,r=2) { hull() for(x=[r,d[0]-r]) for(y=[r,d[1]-r]) translate([x,y,0]) cylinder(h=d[2],r=r); }
module cilindro_y(r,h) { rotate([90,0,0]) cylinder(r=r,h=h,center=true); }
module perfil_xz(p,ancho) { rotate([90,0,0]) linear_extrude(height=ancho,center=true) polygon(p); }
module tramo(a,b,r) { v=b-a; if(norm(v)>0.001) translate(a) rotate(a=acos(v[2]/norm(v)),v=abs(v[0])+abs(v[1])<0.00001?[1,0,0]:[-v[1],v[0],0]) cylinder(h=norm(v),r=r); }
module pasador(p,r=3,w=24) { color(acero) translate(p) cilindro_y(r,w); }
module oruga() {
  c=largo_oruga/2-radio_oruga;
  color(negro) difference(){ hull() for(x=[-c,c]) translate([x,0,radio_oruga]) cilindro_y(radio_oruga,ancho_oruga-2); hull() for(x=[-c,c]) translate([x,0,radio_oruga]) cilindro_y(radio_oruga-4,ancho_oruga+2); }
  color([0.20,0.22,0.23]) translate([-c,-ancho_oruga/2+3,12]) caja_redondeada([2*c,ancho_oruga-6,12],2);
  for(x=[-c,c]) { color([0.23,0.24,0.25]) translate([x,0,radio_oruga]) cilindro_y(radio_oruga-4,ancho_oruga-5); color(acero) translate([x,0,radio_oruga]) cilindro_y(5,ancho_oruga-2); }
  for(i=[0:7]) { x=-c+i*2*c/7; color([0.3,0.31,0.32]) translate([x,0,9]) cilindro_y(6,ancho_oruga-6); color(acero) translate([x,0,9]) cilindro_y(2,ancho_oruga-3); }
  color(negro) {
    for(x=[-c:6:c]) for(z=[1.5,2*radio_oruga-1.5]) translate([x,0,z]) cube([4,ancho_oruga+2,3],center=true);
    for(s=[-1,1]) for(a=[-78:18:78]) translate([s*c,0,radio_oruga]) rotate([0,-s*a,0]) translate([s*(radio_oruga-1),0,0]) cube([3,ancho_oruga+2,4],center=true);
  }

 if(detalle_activo) detalle_oruga();
}
module chasis(){ color([0.18,0.19,0.20]) translate([-58,-separacion_orugas/2,18]) caja_redondeada([116,separacion_orugas,15],4); color(negro) translate([-48,-27,33]) caja_redondeada([96,54,7],3); color(acero) translate([0,0,40]) cylinder(h=6,r=25); for(a=[0:45:315]) color(negro) translate([19*cos(a),19*sin(a),46]) cylinder(h=1,r=1.5); 
 if(detalle_activo) detalle_chasis();
}
module plataforma(){
 color(oro) translate([-61,-43,0]) caja_redondeada([112,86,11],5);
 color(oro) translate([-62,-41,11]) caja_redondeada([48,80,30],7);
 color(negro) translate([-53,-40,40]) caja_redondeada([34,36,2],2);
 for(i=[0:6]) color(negro) translate([-54+i*5,-42,20]) cube([2,1.5,14]);
 color(oro) for(y=[-9,9]) translate([pivote_pluma[0]-10,y-4,10]) caja_redondeada([20,8,20],2);
 pasador(pivote_pluma,3.4,28);
 color(negro) translate([-27,31,41]) cylinder(h=13,r=2.2);

 if(detalle_activo) detalle_plataforma();
}
module cabina(){
 // Posicion local respecto a su anclaje en plataforma; marco y cristales separados visualmente.
 color(oro) translate([-14,-16,0]) caja_redondeada([35,32,4],2);
 color(oro) translate([-14,-16,42]) caja_redondeada([35,32,4],2);
 for(x=[-13,19]) for(y=[-15,13]) color(oro) translate([x,y,3]) cube([2.5,2.5,41]);
 color(vidrio) translate([19.5,-12.5,6]) cube([1,25,34]);
 color(vidrio) for(y=[-14.5,13.5]) translate([-11,y,6]) cube([29,1,34]);
 color([0.22,0.25,0.27]) translate([-13,-12,5]) cube([1,24,34]);
 color(negro) translate([-4,-5,4]) cube([11,13,10]);
 color(negro) translate([-7,-5,12]) cube([4,13,14]);
 color(acero) translate([7,12,6]) cube([2,2,16]);

 if(detalle_activo) detalle_cabina();
}
module brazo_principal(){
 color(oro) perfil_xz([[-8,-7],[30,-12],[largo_pluma*0.58,-9],[largo_pluma-5,-6],[largo_pluma+5,-4],[largo_pluma+5,5],[largo_pluma*0.55,15],[24,13],[-8,8]],20);
 pasador([0,0,0],3.5,26); pasador([largo_pluma,0,0],3.5,26);
 color(oro) for(y=[-11,11]) translate([largo_pluma*.42,y,4]) cilindro_y(5,3);

 if(detalle_activo) detalle_brazo_principal();
}
module brazo_secundario(){
 color(oro) perfil_xz([[-7,-6],[18,-9],[largo_balancin-5,-5],[largo_balancin+4,-4],[largo_balancin+4,4],[largo_balancin*.55,9],[-7,7]],16);
 pasador([0,0,0],3.2,22); pasador([largo_balancin,0,0],3,22);

 if(detalle_activo) detalle_brazo_secundario();
}
module cucharon(){
 // Pared curva aproximada por secciones, laterales y dientes.
 color([0.24,0.25,0.26]) {
 perfil_xz([[-5,6],[14,7],[31,1],[40,-12],[37,-27],[22,-35],[5,-35],[0,-30],[20,-30],[32,-24],[34,-12],[27,-3],[13,2],[-5,2]],ancho_cucharon);
 for(y=[-ancho_cucharon/2+1.5,ancho_cucharon/2-1.5]) translate([0,y,0]) perfil_xz([[-5,6],[14,7],[31,1],[40,-12],[37,-27],[22,-35],[5,-35],[0,-30],[0,-11]],3);
 for(i=[0:4]) translate([0,(i-2)*(ancho_cucharon-8)/4,-32]) rotate([0,15,0]) cube([12,5,4],center=true);
 }
 color(oro) for(y=[-10,10]) translate([0,y,0]) cilindro_y(6,4);
 pasador([0,0,0],3,26);

 if(detalle_activo) detalle_cucharon();
}
module piston_cuerpo(l=38){ color([0.18,0.19,0.2]) cylinder(h=l,r=4.2); color(acero) translate([0,0,l-2]) cylinder(h=3,r=4.7); }
module piston_vastago(l=42){ color(acero) cylinder(h=l,r=2.1); }
module hidraulico(a,b){ v=b-a; d=norm(v); if(d>0.1) { l=d*.55; tramo(a,a+v*.55,4.2); color(acero) tramo(a+v*.52,b,2.1); } }
function rotXZ(p,a)=[p[0]*cos(a)-p[2]*sin(a),p[1],p[0]*sin(a)+p[2]*cos(a)];
// Foco local: X hacia adelante, Z hacia arriba. Exportar carcasa y lente por separado.
module foco_carcasa(){
 color(negro) {
  translate([-5,-5,-2]) caja_redondeada([10,10,3],1);
  translate([-2,-2,0]) caja_redondeada([4,4,7],1);
  translate([0,0,12]) rotate([0,90,0]) difference(){
   cylinder(h=9,r=7,center=true);
   translate([0,0,3]) cylinder(h=4,r=5.6,center=true);
  }
 }

 if(detalle_activo) detalle_foco_carcasa();
}
module foco_lente(encendido=foco_encendido){
 color(encendido ? [1,0.95,0.55] : [0.65,0.72,0.76])
 translate([4,0,12]) rotate([0,90,0]) cylinder(h=1.5,r=5.45,center=true);

 if(detalle_activo) detalle_foco_lente(encendido);
}
module foco(encendido=foco_encendido){ foco_carcasa(); foco_lente(encendido); }
module conjunto_superior(a=angulo_principal,b=angulo_secundario,c=angulo_cucharon,luz=foco_encendido){
 plataforma(); translate([-9,24,11]) cabina();
 translate([foco_x,foco_y,foco_z]) foco(luz);
 p0=pivote_pluma; p1=p0+rotXZ([largo_pluma,0,0],a); p2=p1+rotXZ([largo_balancin,0,0],a+b);
 translate(p0) rotate([0,-a,0]) { brazo_principal(); translate([largo_pluma,0,0]) rotate([0,-b,0]) { brazo_secundario(); translate([largo_balancin,0,0]) rotate([0,-c,0]) cucharon(); } }
 color(negro) hidraulico([10,-13,12],p0+rotXZ([largo_pluma*.46,-13,0],a));
 color(negro) hidraulico(p0+rotXZ([largo_pluma*.54,11,9],a),p1+rotXZ([largo_balancin*.35,11,7],a+b));
 color(negro) hidraulico(p1+rotXZ([largo_balancin*.50,9,5],a+b),p2+rotXZ([10,9,4],a+b+c));
}
module ensamble(e=estado_inicial()){
 translate([e[0],e[1],0]) rotate([0,0,e[2]]) {
   chasis();
   translate([0,separacion_orugas/2,0]) oruga();
   translate([0,-separacion_orugas/2,0]) oruga();
   translate(base_torre) rotate([0,0,e[3]]) conjunto_superior(e[4],e[5],e[6],e[7]>0);
 }
}

// Detalles HD. Cada pieza conserva su origen local y pivotes originales.
module tornillo_y(p,r=1.5,h=1.4){ color(acero) translate(p) rotate([90,0,0]) cylinder(r=r,h=h,center=true,$fn=6); }
module tornillo_z(p,r=1.4){color(acero) translate(p) cylinder(r=r,h=1.2,$fn=6);}
module detalle_oruga(){
 c=largo_oruga/2-radio_oruga;
 for(side=[-1,1]){
  y=side*(ancho_oruga/2-1);
  for(x=[-c,c]){
   color([.28,.29,.30]) translate([x,y,radio_oruga]) cilindro_y(radio_oruga-6,2.4);
   for(a=[0:(modo=="balanced"?90:45):359]) tornillo_y([x+8*cos(a),y+side*1.4,radio_oruga+8*sin(a)],1.3);
   for(a=[0:(modo=="balanced"?60:30):359]) color([.28,.29,.30]) translate([x+13*cos(a),y,radio_oruga+13*sin(a)]) rotate([0,-a,0]) cube([3,2,3],center=true);
  }
  for(i=[0:7]) {x=-c+i*2*c/7; tornillo_y([x,y,9],1.7);}
  for(x=[-c:(modo=="balanced"?12:6):c]) for(z=[2,2*radio_oruga-2]) color([.19,.20,.21]) translate([x,y,z]) cube([3,2,2],center=true);
 }
}
module detalle_chasis(){
 for(x=[-43,43]) for(y=[-22,22]) tornillo_z([x,y,40],2);
 for(a=[0:15:345]) color([.27,.28,.29]) translate([25*cos(a),25*sin(a),42]) rotate([0,0,a]) cube([2,3,3],center=true);
}
module detalle_plataforma(){
 // Rejillas laterales y tapa de servicio, escalones y barandal.
 for(y=[-41.4,41.4]){
  color([.16,.17,.18]) translate([-57,y-.5,24]) cube([30,1,12]);
  for(i=[0:9]) color(oro) translate([-56+i*3,y-1,24]) cube([1,2,12]);
 }
 color([.22,.23,.24]) translate([-48,-35,42]) caja_redondeada([25,26,1.5],2);
 for(i=[0:6]) color([.48,.49,.50]) translate([-46+i*3,-33,43.5]) cube([1,22,.8]);
 for(x=[-47,-25]) for(y=[-34,-12]) tornillo_z([x,y,44]);
 for(z=[2,7]) color([.23,.24,.25]) translate([17,42,z]) caja_redondeada([19,5,2],1);
 color(negro) {tramo([-12,-35,41],[-12,-35,53],1.2); tramo([-12,-35,53],[8,-35,53],1.2); tramo([8,-35,53],[8,-35,11],1.2);}
 color([.85,.85,.78]) translate([-62.2,-14,22]) rotate([90,0,-90]) linear_extrude(.5) text("IoT",size=7,halign="center");
}
module detalle_cabina(){
 color([.16,.17,.18]) translate([-12,-13,4]) cube([31,26,1]);
 color([.22,.23,.24]) translate([12,-11,7]) caja_redondeada([6,22,7],1);
 for(y=[-9,9]) {color(negro) tramo([4,y,9],[6,y,18],1); color(negro) translate([6,y,18]) sphere(r=2);}
 color([.32,.33,.34]) translate([-5,-7,13]) caja_redondeada([10,14,2],1);
 for(y=[-15,14]) {color(oro) translate([-2,y,5]) cube([2,1.5,36]); color(negro) translate([5,y,18]) cube([6,1.5,1.5]);}
 color(negro) tramo([20.8,-8,8],[20.8,7,32],.65);
 color(negro) tramo([20.8,7,32],[20.8,7,38],.55);
 color(negro) tramo([17,-15,35],[22,-21,35],1);
 color([.18,.19,.20]) translate([21,-23,32]) caja_redondeada([3,5,9],1);
 color(acero) translate([24,-22.5,33]) cube([.4,4,7]);
}
module detalle_brazo_principal(){
 for(y=[-10.5,10.5]){
  color([.77,.48,.025]) translate([0,y,0]) perfil_xz([[8,-5],[30,-8],[largo_pluma*.65,-4],[largo_pluma-10,-2],[largo_pluma*.65,5],[30,9],[8,5]],1.4);
  for(x=[0,largo_pluma]) tornillo_y([x,y*1.23,0],2.2,2);
 }
 for(y=[-7,7]) color(negro) {tramo([12,y,10],[30,y,15],1.15);tramo([30,y,15],[largo_pluma*.55,y,17],1.15);tramo([largo_pluma*.55,y,17],[largo_pluma-10,y,8],1.15);}
}
module detalle_brazo_secundario(){
 for(y=[-8.5,8.5]){color([.77,.48,.025]) translate([0,y,0]) perfil_xz([[8,-4],[20,-6],[largo_balancin-9,-2],[largo_balancin*.5,5],[8,4]],1.3);for(x=[0,largo_balancin]) tornillo_y([x,y*1.3,0],2,2);}
 color(negro) {tramo([8,0,8],[largo_balancin*.55,0,10],1.1);tramo([largo_balancin*.55,0,10],[largo_balancin-7,0,5],1.1);}
}
module detalle_cucharon(){
 for(y=[-ancho_cucharon/2-0.5,ancho_cucharon/2+0.5]) color([.38,.39,.40]) translate([0,y,0]) perfil_xz([[12,2],[29,-3],[35,-13],[32,-24],[25,-29],[27,-22],[30,-13],[25,-5]],2);
 for(y=[-ancho_cucharon*.3,0,ancho_cucharon*.3]) color([.32,.33,.34]) translate([0,y,0]) perfil_xz([[31,-2],[40,-12],[37,-27],[22,-35],[22,-37],[39,-29],[42,-12],[33,-1]],3);
 for(i=[0:4]) color(acero) translate([-5,(i-2)*(ancho_cucharon-8)/4,-32]) perfil_xz([[-7,-1],[4,-3],[7,2],[-2,3]],4.5);
}
module detalle_foco_carcasa(){
 for(x=[-4:-1:-7]) color(negro) translate([x,0,12]) rotate([0,90,0]) cylinder(r=6.5,h=.7);
 for(y=[-5,5]) tornillo_y([0,y,12],1.2);
}
module detalle_foco_lente(encendido){
 for(y=[-2.6,0,2.6]) for(z=[-2.6,0,2.6]) color(encendido?[1,1,.8]:[.85,.88,.9]) translate([4.85,y,12+z]) rotate([0,90,0]) cylinder(r=.95,h=.3);
}

if(pieza=="ensamble") { ensamble(pose); if(mostrar_suelo) color([.35,.37,.39]) translate([-180,-140,-3]) cube([520,280,2]); }
else if(pieza=="chasis") chasis();
else if(pieza=="oruga_izquierda" || pieza=="oruga_derecha") oruga();
else if(pieza=="plataforma") plataforma();
else if(pieza=="cabina") cabina();
else if(pieza=="brazo_principal") brazo_principal();
else if(pieza=="brazo_secundario") brazo_secundario();
else if(pieza=="cucharon") cucharon();
else if(pieza=="piston_cuerpo") piston_cuerpo();
else if(pieza=="piston_vastago") piston_vastago();

else if(pieza=="foco_carcasa") foco_carcasa();
else if(pieza=="foco_lente") foco_lente();
