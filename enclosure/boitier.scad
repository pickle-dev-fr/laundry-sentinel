// laundry-sentinel : boîtier v0 (ESP32-C3 SuperMini + module GY-521 MPU6050 côte à côte)
// Licence : CERN-OHL-S v2
//
// Toutes les cotes marquées « À MESURER » sont estimées : les corriger au pied à
// coulisse (ou à la règle) dès réception des cartes, puis réexporter les STL.
//
// Export : openscad -D 'piece="fond"' -o fond.stl boitier.scad
//          openscad -D 'piece="couvercle"' -o couvercle.stl boitier.scad
//          openscad -D 'piece="plateau"' -o boitier.stl boitier.scad   (les deux pièces)

piece = "vue";            // "fond", "couvercle", "plateau" (les deux côte à côte) ou "vue"

/* [Impression] */
jeu    = 0.3;             // jeu autour des cartes et entre fond et couvercle
paroi  = 2.0;             // épaisseur des parois
fond_e = 4.0;             // épaisseur du fond (loge les aimants par-dessous)
couv_e = 2.0;             // épaisseur du couvercle
h_int  = 12;              // hauteur intérieure (cartes + fils pliés)
$fn    = 48;

/* [Carte ESP32-C3 SuperMini] */
sm_l   = 22.6;            // longueur, côté USB-C compris (doc : 22,52)
sm_w   = 18.0;            // largeur (doc : 18)
sm_e   = 1.0;             // épaisseur du circuit, À MESURER
usb_h  = 3.3;             // hauteur du connecteur USB-C au-dessus du circuit, À MESURER
sm_cale = 2.0;            // la carte est surélevée : prise USB alignée, soudures dessous dégagées
// Positions mesurées depuis le bord USB-C (x) et le bord gauche, USB vers soi (y)
led_x  = 15.0;  led_y  = 4.0;   // LED bleue (GPIO8), À MESURER
boot_x = 5.5;   boot_y = 3.5;   // bouton BOOT, À MESURER

/* [Module accéléromètre GY-521 (MPU6050)] */
acc_l  = 21.2;            // longueur (côté des 8 broches), À MESURER
acc_w  = 16.0;            // largeur, À MESURER
acc_trou_d   = 3.0;       // diamètre des 2 trous de fixation, À MESURER
acc_trou_bord = 2.5;      // distance centre du trou / bords, À MESURER
acc_e  = 1.6;             // épaisseur du circuit, À MESURER
plot_h = 4.0;             // hauteur des plots (les soudures sous le module ne touchent pas le fond)
picot_d = acc_trou_d - 0.4;   // picots qui passent dans les trous du module
serrage = 0.2;            // le couvercle écrase le module de 0,2 mm sur ses plots

/* [Aimants] */
aim_d  = 8.0;             // diamètre des aimants ronds
aim_e  = 2.0;             // épaisseur des aimants
aim_jeu = 0.0;            // 0 = emmanchés en force (les petits trous sortent un peu
                          // plus étroits à l'impression) ; 0,1 à 0,2 si ça ne rentre pas
aim_par_carte = 1;        // 1 ou 2 aimants sous chaque carte

/* [Fermeture du couvercle] */
clip_r   = 0.6;           // saillie des bossettes de la lèvre (clipsage)
clip_l   = 8;             // longueur des bossettes
clip_z   = 1.5;           // hauteur de la bossette sous le bord du fond

/* [Calculs] */
ecart  = 6;               // passage des fils entre les deux cartes
int_l  = jeu + sm_l + ecart + acc_l + jeu;
int_w  = max(sm_w, acc_w) + 2*jeu + 4;   // 2 mm de chaque côté pour les fils
ext_l  = int_l + 2*paroi;
ext_w  = int_w + 2*paroi;
ext_h  = fond_e + h_int;
sm_x0  = paroi + jeu;                     // coin de la SuperMini (contre la paroi USB)
sm_y0  = paroi + (int_w - sm_w)/2;
acc_x0 = paroi + jeu + sm_l + ecart;
acc_y0 = paroi + (int_w - acc_w)/2;
usb_z  = fond_e + sm_cale + sm_e + usb_h/2;   // centre de la prise USB-C

module arrondi(l, w, h, r=2) {
    hull() for (x=[r, l-r], y=[r, w-r]) translate([x, y, 0]) cylinder(r=r, h=h);
}

module fond() {
    difference() {
        union() {
            difference() {
                arrondi(ext_l, ext_w, ext_h);
                translate([paroi, paroi, fond_e]) cube([int_l, int_w, h_int + 1]);
            }
            // cale de la SuperMini : deux barrettes sous ses petits côtés seulement,
            // pour laisser libres les soudures des broches le long des grands côtés
            for (x = [sm_x0, sm_x0 + sm_l - 1.5])
                translate([x, sm_y0, fond_e]) cube([1.5, sm_w, sm_cale]);
            // butées qui empêchent la carte de glisser (côté antenne et sur les côtés)
            translate([sm_x0 + sm_l + jeu, sm_y0 + 3, fond_e]) cube([1, sm_w - 6, sm_cale + 1.5]);
            for (y = [sm_y0 - jeu - 1, sm_y0 + sm_w + jeu])
                for (x = [sm_x0, sm_x0 + sm_l - 1.5])
                    translate([x, y, fond_e]) cube([1.5, 1, sm_cale + 1.5]);
            // plots de l'accéléromètre, surmontés d'un picot qui passe dans chaque trou
            // du module (les trous sont sur le bord opposé aux broches)
            for (x = [acc_trou_bord, acc_l - acc_trou_bord])
                translate([acc_x0 + x, acc_y0 + acc_w - acc_trou_bord, fond_e]) {
                    cylinder(d=acc_trou_d + 3, h=plot_h);
                    cylinder(d=picot_d, h=plot_h + acc_e + 1);
                }
        }
        // rainures où se clipsent les bossettes du couvercle (grands côtés)
        for (x = [int_l/4, 3*int_l/4], y = [paroi, paroi + int_w])
            translate([paroi + x - (clip_l + 1)/2, y, ext_h - clip_z])
                rotate([0, 90, 0]) cylinder(r=clip_r + 0.1, h=clip_l + 1);
        // encoche pour soulever le couvercle avec un tournevis (côté opposé à l'USB)
        translate([ext_l - paroi - 1, ext_w/2 - 3, ext_h - 1]) cube([paroi + 2, 6, 2]);
        // passage de la prise USB-C (assez large pour le surmoulage du câble)
        translate([-1, sm_y0 + sm_w/2 - 6.25, usb_z - 3.5])
            cube([paroi + 2, 12.5, 7]);
        // logements des aimants, ouverts par-dessous, répartis sous chaque carte :
        // l'aimant affleure, au contact direct du métal de la machine
        // (2 aimants par carte : espacés de 3 mm, centrés sur la carte)
        for (carte = [[sm_x0, sm_y0, sm_l, sm_w], [acc_x0, acc_y0, acc_l, acc_w]])
            for (i = [0 : aim_par_carte - 1])
                translate([carte[0] + carte[2]/2 + (i - (aim_par_carte - 1)/2)*(aim_d + 3),
                           carte[1] + carte[3]/2, -0.01])
                    cylinder(d=aim_d + aim_jeu, h=aim_e + 0.1);
    }
}

module couvercle() {
    levre = 3;            // lèvre qui s'emboîte dans le fond
    lev_e = 1.2;
    difference() {
        union() {
            arrondi(ext_l, ext_w, couv_e);
            translate([paroi + jeu/2, paroi + jeu/2, couv_e]) difference() {
                cube([int_l - jeu, int_w - jeu, levre]);
                translate([lev_e, lev_e, -1]) cube([int_l - jeu - 2*lev_e, int_w - jeu - 2*lev_e, levre + 2]);
            }
            // bossettes de clipsage sur les grands côtés de la lèvre
            for (x = [int_l/4, 3*int_l/4], y = [paroi + jeu/2, paroi + int_w - jeu/2])
                translate([paroi + x - clip_l/2, y, couv_e + clip_z])
                    rotate([0, 90, 0]) cylinder(r=clip_r, h=clip_l);
            // 2 tubes qui plaquent le module sur ses plots, autour des picots :
            // le module est pris en sandwich, sans vis ni colle
            for (x = [acc_trou_bord, acc_l - acc_trou_bord])
                translate([acc_x0 + x, ext_w - (acc_y0 + acc_w - acc_trou_bord), couv_e])
                    difference() {
                        cylinder(d=acc_trou_d + 3, h=h_int - plot_h - acc_e + serrage);
                        cylinder(d=picot_d + 0.8, h=h_int);
                    }
            // patin qui appuie sur le dessus de la prise USB-C : la carte ne bouge pas
            // quand on branche le câble
            translate([sm_x0 + 1, ext_w - (sm_y0 + sm_w/2) - 3, couv_e])
                cube([4, 6, h_int - sm_cale - sm_e - usb_h]);
        }
        // trous de la LED et du bouton BOOT (le couvercle est imprimé à l'envers : miroir en y)
        translate([sm_x0 + led_x, ext_w - (sm_y0 + led_y), -1]) cylinder(d=2.5, h=couv_e + 2);
        translate([sm_x0 + boot_x, ext_w - (sm_y0 + boot_y), -1]) cylinder(d=3.5, h=couv_e + 2);
    }
}

if (piece == "fond") fond();
else if (piece == "couvercle") couvercle();
else if (piece == "plateau") { fond(); translate([0, ext_w + 5, 0]) couvercle(); }
else {
    fond();
    color("SteelBlue", 0.6) translate([0, ext_w, ext_h + couv_e + 0.5]) rotate([180, 0, 0]) couvercle();
}
