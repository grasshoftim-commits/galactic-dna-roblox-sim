--!strict
-- Made by the workshop from the textured meshes; see BrickGrid.
return {
	width = 0.3587,
	palette = {
		"c52b20",
		"2e0806",
		"d3b569",
		"bc58ac",
		"38262e",
		"d08e40",
		"770f02",
		"d56f2f",
		"b55c0f",
		"a41b0e",
		"d83e33",
	},
	glow = {},
	pieces = {
		fire_phoenix_body = "-2 -13 -5 5 27 11 1.5200 7.9430 3.3210|88.2a3.a7.3c2.c.c32.3a2.2ka66.a2k4a2j3ac2a2fc3fijif.3c2.c.c23.2k2.aka2.aka61.3aj2ajagja3.2a3.2a3.ah3.ajg.bh.3k2.a2k17.3a2.3a2.3a2.hih2.2hf46.8aj2a3.ja3.2a3.2a3.2a3.a2g.2g.g.gk.3a2.agak.3k2.3k7.haf.hjajf.agj2.hgh2.3h36.10aj3.jk3.2k3.2k3.2k3.k2j.gk.f.f2.a.2k.j.j3c.2c.3k2.3k12.cac2.cac2.c.c2.3h2.3h2.3h21.a3j5aka3.aj3.2k3.2k3.2k3.kj3bg2jbgj.3c2.jak2.2ca2.3c2.3k2.3k12.3c2.cac2.cac2.c.c2.cgc2.kgk2.3k2.3a6.a4ja3j2k3.2k3.2k3.jk3.2k3.ka3k2a4k56.fkf2.faf2.h2k2.2ak2.k.k2.abi2.bgb.ajgjka3.2k3.2k3.2k3.2k3.kg3.2g3kg66.f.f2.c.f2.fkf2.3k2.3k2.3k.aj.2ak3.2k3.2kg.j2kbkb6ka3kgj3k92.k2a2.3a.20k116.3k2.3k66.",
		fire_phoenix_head = "-2 -3 -3 5 7 7 1.2040 1.7200 1.8230|7.f29.f3.3c2.fcf27.a2f2.3g2.3j2.3c17.f2h2.f.h2.3g.c3f3c.2c11.ahj2.3j2.j2g.ci.fc.c.c17.3j2.3j2.c.2c.c.c2.f.f27.c.c6.",
		fire_phoenix_left_wing = "-7 -10 -3 15 21 7 5.2330 6.1770 2.5040|42.ci12.k2jk10.5k10.2ka2k12.j26.k13.2k13.a2k12.2k152.k13.3k10.2cif2k9.2c3gk9.c2g2.k7.2cik3jk7.cf2kjgj8.fhgj10.f2h2k10.2h3k10.ag3k9.h3a2k10.2a2k135.4k9.2f4k8.h2fh3k8.kchfi2jk7.j2c.4k6.a2c2.4k5.kac2.2j2a6.3c2.a9.2cf2.k8.2cf2.2k8.2ci2.2k9.f2.3k8.3aj2k9.2kh123.2k10.3f2k9.fh3fk8.2fkj3c7.2k2a3ca7.2ka2cf2k6.fiajc2h2k6.hka.f2hj7.hkcf2h2k7.ka.c2hk8.ach2i2k8.3c.3k7.h2c.a2k8.2hihc10.2h165.k14.2k2c9.2h2k2c9.fh2k2c8.3fk2c9.f3a2c9.2kak2ck8.k2acfck8.2aj2c2k8.a2hi2c9.3h12.3h12.2h193.f14.h14.2k12.hkak11.3ak11.3ah11.ai2h11.a3h11.3h12.3h12.fh13.2h223.k14.ak13.k2h12.chk12.chk12.ca13.fa13.fa13.",
		fire_phoenix_right_wing = "-7 -10 -3 15 21 7 5.2670 6.1830 2.5050|31.kc12.ka2k11.4k11.5k12.ja46.2k12.hka13.2k145.k13.3k11.2kfcfc9.kgfgic9.k2.gk2c8.kg2jki2c8.2ja2kfc11.aj2f11.2k2hf10.3k2h10.2ka2gc9.3k2ac10.2k3a127.3k11.4k2f9.2kci3f7.k2j2f2ik7.4k2.ca7.4k2.fck7.ajaj2.2ck9.j2.fck9.kj.ifca8.2k2.f2c8.2k2.ifc8.3k2.ic9.2kjbka12.h2k112.2k13.2k3f11.a2f2hf8.fcijkfh8.a3ca3k7.2k3ca2ka6.ka2hcjahf7.a2hc.a2h7.2kh2icah8.khic.ak8.khig.aj9.ka2.ca9.2ka.fch10.c2i2h13.2h162.k12.c2k11.cac2hf10.cjkh2f9.2ckh2f9.cf3ah9.a2cakh8.kcicjah8.2k2ic2a9.2cihi13.3h12.3h13.2h14.h179.f14.h13.2k12.3kh11.h2ak11.2hak11.2hik11.3ha12.k2h12.3h13.2h13.2h224.k13.2k12.2hk12.khf12.khc13.ac13.ah13.ah",
		fire_phoenix_tail = "-8 -5 -4 17 11 9 5.3910 2.9250 3.0100|142.2a.2a12.2ak2a12.2a2.a114.a3.a12.2a.2a12.5a12.5k12.2k.2k63.h3.2h9.2a2h.ih2a8.3ag.h3a9.3aj3a10.3aj3a11.2k.2k12.5k25.k17.2khf3.2f2k5.ck2ai3.fihkc4.fahk2i.ijhija5.3a2g.2gi2a7.ka2bj2b2a9.kgbjbgk11.kg.gk12.ka3k13.3k26.k2a7.kak3.caj2af3.h.agkc.3cgaji3.i2jf3c.c2gejbe.e2begjc2.2ajkj2babejkj2a5.kj2babdjk9.jkbkakj11.3kjk13.2k44.2a9.2a3.c2a9.jac2.f2be7.2bgf2.agka.2e.2e.jk2a5.a.eba2b.ak9.eba2d12.kjkak109.2kg2c5.cfjak2.2ka2c2e.2e2c3a7.2e.de12.2e.2d126.2k3c5.3cak2.ka2c6.2cfak7.2e2.d12.e3.d128.2c7.2c6.2c7.2c6.c9.c105.",
		fire_phoenix_left_leg = "-1 -2 -1 3 5 3 0.7660 1.4120 1.0280|.3cfg2cg2cj2cj.hjcfgc.gc.jcfg3.cfgcfg2cg2cg",
		fire_phoenix_right_leg = "-1 -3 -1 3 7 3 0.7700 1.6400 1.0200|3.2c.jf.jfcj2cj2cji.2j.2j.2g.jicj.cj.cj2c9.2gcj2cjfcjfc",
	},
}
