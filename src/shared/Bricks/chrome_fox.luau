--!strict
-- Made by the workshop from the textured meshes; see BrickGrid.
return {
	width = 0.3001,
	palette = {
		"463f38",
		"e0ddd7",
		"fa7442",
		"b5ada4",
		"b22800",
		"040403",
		"ebab8a",
		"9b8d80",
		"2a1f1a",
		"ccc8c1",
		"72695e",
	},
	glow = { 3 },
	pieces = {
		chrome_fox_body = "-2 -4 -7 5 9 15 1.2880 2.0410 4.4100|6.jfj2.3j2.3j2.cjc2.cjc2.gjg2.3j2.jdj6.2jdjh2j.jh2j.jhjc.cg2c.2c2g.gj.j.j2.3f6.k3dhki.a2hi.ik2h.kh2d.2dj2fdj.jfd2.3f2.egec2fd4f.afif.fikf.fhj3fj.3f11.2egeck3.2i3.2f3.2f3.i5f15.2jgcjd3.hd3.ha3.ad3.kd3fk.3f11.2jce2j3.dj3.jc3.cj3.c2jd2j.3j11.2jec2j3.2j3.jc3.2c3.c2jd2j.jkj3.j7.2j2c2j3.dj3.dc3.cj3.c2jg2j.3g11.2fec2f3.hg3.gc3.cj3.c2j.2j.3g11.hdeckh3.ie3.ec3.cj3.3jg2j.3g11.2ke3a3.2f3.fi3.ik3.k2jfjk.3g11.6f3.2f3.fi3.2f3.h2jfji15.i3fkh3.kh3.hd3.dj3.j2bf2j16.3f.j3f2j2f3j2f3j3f2j3fj15.",
		chrome_fox_head = "-5 -5 -3 11 11 7 2.9460 2.5560 2.0020|4.hid8.jfj8.aij96.3i8.j.j8.3j95.2gkg7.ka.ak6.cgjgc5.3cjceg5.5j6.6j60.5g5.jh3.hj4.2j3.2j3.jcd3.d2j2.ic5.cj.2j2d4ja5jdh4d7j.2ji3ji2j3.7j5.5j7.2j3.k2fgk5.2j3.2j4.j5.j3.2j5.2j.ja7.f2jfkf3.3f3jbfdfdf2b2jdk2j.jfdh2ja2j3.2ja4j5.5j7.2j3.j3fj5.dj2.3j4.2j3.2j3.3j3.2j3.3j3.6jkd3j2d4jbkd2jhbd3ja2j.2jk6j3.7j5.5j7.2j4.3j7.h3jh6.5j6.5j6.5j6.5j58.",
		chrome_fox_front_left_leg = "-2 -7 -3 5 15 7 0.9630 3.7530 1.9430|2.2j3.jf68.2j2.i2j2.bib3.2b4.b53.2j2.afk2.j2g2.gbg2.3b3.2b3.2b12.2dh2.jdk2.jdf2.jdf2.dhf13.2g2.3g2.3g2.j2g2.2bg2.3b2.g2i2.jgd2.2dh2.j.f2.j.f2.j.f2.jkf2.baf23.2g2.3g2.j2g2.jhd2.d.hi.j.hi.j.f.ik.f.af.f.dk.f2.bhf33.ja2.j2k2.3j2.jgk2.j.f2.j.f.ka.f2.b.f2.bcf47.dha2.dha2.bdf2.2bf2.bce2.bce.",
		chrome_fox_front_right_leg = "-2 -7 -3 5 15 7 0.9710 3.7560 1.9440|.2j3.2j68.3j2.2ja2.2bi2.2b58.2j3.2fh2.3g2.g2b2.3b2.2b3.2j13.hdk2.2hj2.kdh2.f2b2.egb12.2k3.3g2.3g2.3g2.gjg2.gdb2.ikd2.dfj2.3d2.f.j2.f.j2.f.j2.f.b2.ecb22.2g3.3g2.3g2.iaj.ad.a.ad.j2.f.j2.f.ka.f.ih.f.2j.fib32.2j3.2dj2.3j2.2cj2.f.j2.f.j2.f.ih.f.j2.ecb47.khd2.ahk2.f2k2.agb2.ecb2.ecb.",
		chrome_fox_hind_left_leg = "-2 -7 -2 5 15 5 0.9620 3.7610 1.4590|46.d2g2.hka2.2kf2.jhf2.gce2.2ce37.2kg2.j2g2.j.a2.j.f.kd.f.hd.f.dk.f2.jhf3.f4.j8.2h3.2h3.2h3.2h3.jhj2.a.ia.j.di.j.f.hj.f.hi.f.dj.f2.jaf2.3j2.hdj2.2hd2.2h3.2h3.jh3.2j3.jhd2.jkji.3g2.dhf2.jhf2.jgf2.jgf2.jce3.2j2.2aj2.kfi2.2j3.2j3.2j3.2j3.2j18.dhk2.jdk11.",
		chrome_fox_hind_right_leg = "-2 -7 -2 5 15 5 0.9630 3.7590 1.4760|46.k2h2.k2h2.fhd2.e2h2.ecg2.icg37.3h2.3j2.i2j2.f.j2.f.ia.f.2d.f.2j.fib3.f4.j9.2d3.2d3.2d3.kd2.2hj.2k.k.ad.j2.f.j2.f.ja.f.ah.f.kj.fkb2.3j2.jda2.dkd3.jd3.jd3.2j3.2j2.jdj2.jkj2.2hj2.fhj2.fhj2.fbj2.egb2.ecb2.2j3.dkh2.daf3.2j3.2j3.2j3.2j3.2j17.ahd2.kdj11.",
		chrome_fox_tail = "-4 -7 -5 9 15 11 2.2750 3.7460 2.8040|30.kfh6.2jd105.cec6.gcg6.gfc6.3j6.3j86.g3j5.2gfc6.g.g5.cg.gj5.j.j6.3j6.3j78.3j5.igjai4.ec.ce4.j2.2e4.aj.ji4.2jf2j5.hak77.jk.2j4.iafaj3.jf.f.fj2.2j3.2j2.jf.f.fj3.j3fj4.2j2ij4.j2.2j67.2j.2j4.jf.fj3.2j3f2j2.ja4fj2.j3f.fj2.ja3faj2.2jfkfj3.6j5.2jb59.2j.2j4.jd.kj3.jd3f2j2.jd3fhd2.j.3f.j.2j.3f.3jh.fifjdj.jfhjfib2.2jdjkjb4.jbj67.2jh.k2j2.jki.ajk2.jdf.fhj.2jaf.kah.jdk2adkhd.jafki.b2.2jkhkdj2.jdkbajb4.3b6.b2j50.j3.j4.j3.j3.jha.k2j2.j2h.akj2.dh3.hj2.2jd.djb2.2j2fhjb2.jhkdkhb2.jdbdbdb4.bdb6.2jb6.2jb41.j3.j4.j3.j3.jd3.dj2.jd3.dj20.2j3.2j2.jdbfbdb2.j.bjb.j4.bjb6.3b7.b125.j8.b4.",
	},
}
