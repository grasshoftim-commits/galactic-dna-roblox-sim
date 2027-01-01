--!strict
-- The same shape as in Plates as coarse cells, see BrickGrid. Made by the workshop.
return {
	width = 0.40489,
	palette = {
		"7a34b0",
		"f0a0c0",
		"44206c",
		"e88a20",
		"ffb83c",
		"17131c",
		"ffe040",
		"e0a030",
		"e0508a",
		"f4ead0",
		"e6d8b0",
	},
	glow = { 5, 7 },
	exact = true,
	face = 7,
	pieces = {
		pterodactyl_body = "-3 -6 -6 7 13 13 2.5920 3.8628 4.5040|121.3b3.a3ba2.a3ba2.5a2.5a58.a3ba2.5b2.5b2.5a2.5a2.5a45.3b3.a3ba2.a3ba2.a3ba2.5a2.5a2.2ad2a4.d40.2bc3.2cb2c2.a3ba2.a3ba2.5a2.2ad2a2.2ad2a4.d32.a2bca2.2cb2c2.a3ba2.a3ba2.a3ba2.5a2.2ad2a2.2ad2a4.e6.e25.5b2.5b2.a3ba2.a3ba2.5a2.2ad2a2.2ad2a2.2ad2a33.b3.a3ba2.a3ba2.a3ba2.a3ba2.5a2.2ad2a2.2ad2a2.2ad2a37.a3ba2.a3ba2.a3ba2.5a2.5a2.5a4.d6.e6.e32.5a2.5a2.a3ba2.5a2.2ad2a2.2ad2a4.d46.5a2.5a2.5a2.5a2.2ad2a2.2ad2a4.e6.e46.5a2.5a2.5a2.5a134.",
		pterodactyl_head = "-4 -8 -11 9 17 23 3.1969 5.3165 8.7745|211.h152.h8.h143.h7.3h7.h133.jhj6.3h7.h133.jhj6.fhf6.3h132.3h6.3h6.3h132.jhj6.3h6.3h5.2f.2f121.a3ha4.a3ha3.gf3hfg2.gf3dfg2.2f.d.2f111.5a4.5a3.2f3a2f2.2g3d2g2.f.3d.f5.d97.3a5.5a4.5a4.5a4.2ad2a5.3d7.d79.3a6.3a6.3a5.5a4.5a4.5a4.2ad2a5.3d7.d8.d61.3a6.3a6.3a6.3a5.5a4.5a4.5a4.2ai2a6.d7.3d7.d8.i52.3a6.3a6.3a6.3a5.5a4.5a4.5a4.2ai2a6.i8.d8.d8.i52.3a6.3a6.3a6.3a6.3a6.3a16.i8.i8.i8.i8.i52.3a6.3a6.3a6.3a6.3a34.i8.i8.i8.i61.3a6.3a6.3a52.i8.i8.i70.3a70.i8.e8.e143.e8.e152.e8.e143.e8.e152.e166.",
		pterodactyl_jaws = "-1 -1 -3 3 3 7 0.9200 0.3491 2.0766|12.3h6.3h6.3h6.3h6.3h12.",
		pterodactyl_left_leg = "-3 -7 -3 7 15 7 2.1169 4.6571 2.5450|3.k102.k.k.k2.k.k.k93.5c2.5c46.a47.3c4.3c4.3c4.3e4.3e5.c6.c12.3a4.3a4.3a4.3a4.3a25.3c4.3c4.3e4.3e5.c6.c12.3a4.3a4.3a4.3a4.3a19.c6.c20.e34.a5.3a4.3a4.3a19.c6.c75.3a16.",
		pterodactyl_left_wing = "-13 -12 -4 26 19 13 9.7298 4.0374 2.9377|724.a24.2a466.2a22.3ad21.5a21.2a392.d24.2d22.a2da20.2a2da20.5a19.4a22.2a73.k25.k192.d24.2d23.2d23.2d24.2d22.a2d21.ai3a20.4a19.a2.3a20.2k24.2k24.k217.d23.2d23.2d24.2d22.iad22.2i2a20.4i17.2a2.a.2a17.5a2.2a19.3ak265.d25.2d22.iad22.2ia21.4i21.a2i20.3dai15.7a2.a17.8a23.2a265.ied22.2i22.4i21.3i20.3dai18.a5d19.i2a2d17.a.5a21.4a269.ie21.i.2i21.3i20.3d2i18.a5da17.2ia3d18.4i.a19.a3i22.a296.2i21.3d2i19.5d18.2ia3d20.2ia19.2e2i23.a321.e21.d2.de19.ie3d21.i20.e25.e322.e25.e20.e24.ie877.",
		pterodactyl_right_leg = "-3 -7 -3 7 15 7 2.1169 4.6571 2.5450|3.k102.k.k.k2.k.k.k93.5c2.5c46.a47.3c4.3c4.3c4.3e4.3e5.c6.c12.3a4.3a4.3a4.3a4.3a25.3c4.3c4.3e4.3e5.c6.c12.3a4.3a4.3a4.3a4.3a19.c6.c20.e34.a5.3a4.3a4.3a19.c6.c75.3a16.",
		pterodactyl_right_wing = "-12 -12 -4 26 19 13 9.7298 4.0374 2.9377|705.a25.2a466.2a24.d3a22.5a24.2a385.d25.2d24.a2da23.a2d2a22.5a24.4a24.2a80.k25.k170.d25.2d25.2d25.2d24.2d25.2da23.3aia23.4a23.3a2.a24.2k24.2k25.k197.d26.2d24.2d25.2d25.dai23.2a2i24.3i24.2a.a2.2a18.2a2.5a20.k3a250.d24.2d25.dai24.a2i24.4i24.2ia24.ia3d22.a2.7a17.8a19.2a250.dei25.2i24.4i24.3i24.ia3d22.a5da22.2d2ai23.5a.a20.4a245.ei25.2i.i24.3i24.2i3d22.a5da22.3da2i22.a.4i23.3ia25.a273.2i24.2i3d23.5d23.3da2i23.a2i26.2i2e24.a301.e25.ed2.d23.3dei25.i30.e25.e300.e25.e30.e25.ei863.",
		pterodactyl_tail = "-1 -2 -8 3 5 17 0.9000 1.1360 6.4696|3.6a.a7.9a6.9a6.6a.a7.6a9.6c9.6c9.6c10.c.3c12.3c13.a14.a14.a2.a11.a2.a13.3d12.3d18.",
	},
}
