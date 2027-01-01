--!strict
-- The same shape as in Plates as coarse cells, see BrickGrid. Made by the workshop.
return {
	width = 0.40013,
	palette = {
		"2a3e78",
		"c8862c",
		"e0b070",
		"182446",
		"50e8ff",
		"17131c",
		"ff7a2a",
		"f4ead0",
		"5c1020",
		"2c84e0",
		"c0303a",
		"e6d8b0",
	},
	glow = { 5, 7 },
	exact = true,
	face = 7,
	pieces = {
		raptor_body = "-3 -6 -8 7 13 17 2.7000 4.1594 6.3231|15.5a2.5a2.5a2.5a59.3c3.a3ca2.a3ca2.a3ca2.a3ca2.5a2.5a2.5a4.d6.d26.3c3.a3ca2.a3ca2.a3ca2.a3ca2.5a2.5a2.5a4.d6.d6.e6.e12.3c3.a3ca2.a3ca2.a3ca2.a3ca2.5a2.5a2.5a38.3c3.a3ca2.a3ca2.a3ca2.a3ca2.5a2.5a2.2ad2a4.d6.d26.3c3.a3ca2.a3ca2.a3ca2.a3ca2.5a2.5a2.2ad2a4.d6.d6.e19.3c3.a3ca2.a3ca2.a3ca2.a3ca2.5a2.5a2.5a4.d6.d6.e6.e12.3c3.b3cb2.b3cb2.b3cb2.b3cb2.5b2.5b2.5a4.d33.3c3.b3cb2.b3cb2.b3cb2.b3cb2.5b2.5b2.2ad2a4.d6.d26.3c3.b3cb2.b3cb2.b3cb2.b3cb2.5b2.5b2.2ad2a4.d6.e6.e6.e12.3c3.b3cb2.b3cb2.b3cb2.b3cb2.5b2.5b45.3c3.b3cb2.b3cb2.b3cb2.b3cb2.5b2.5b4.d6.d6.d26.3c3.b3cb2.b3cb2.b3cb2.b3cb2.5b2.5b4.d6.d6.e32.5b2.5b2.5b2.5b2.5b2.5b18.e6.e25.5b2.5b2.5b2.5b2.5b2.5b4.d6.d39.5b2.5b2.5b2.5b2.5b2.2bd2b4.d6.d76.d6.d6.e6.e17.",
		raptor_head = "-5 -9 -10 11 19 21 3.6816 6.4106 7.7811|103.f.f175.h7.h3ih7.3a8.3a8.3a161.2h2.h6.h3ih7.3a8.3a8.3a172.h3ih7.3a8.3a183.h3ih7.3a8.3a183.h3ih7.3a8.3a172.h3.h6.h3ih7.3a8.3a7.gf.fg6.2f.2f5.2f3.2f137.h3.h6.h3ih6.5a6.5a5.3fa3f4.3fa3f3.4f.4f2.2f2.j2.2f6.j129.a3ia6.5a6.5a5.f5af4.f5af3.2f5.2f2.2f2.j2.2f6.j10.j10.j107.5a6.5a6.5a6.5a6.5a8.d10.d10.d10.j10.e96.5a6.5a6.5a6.5a6.5a6.5a6.j.d.j6.j.j.j8.d10.d10.e10.e10.e63.5a6.5a6.5a6.5a6.5a6.5a6.5a6.j.j.j5.2j.j.2j7.j10.d10.e74.5a6.5a6.5a6.5a6.5a6.5a6.5a6.5a8.d10.d7.2j.j.2j7.j10.e63.5a6.5a6.5a6.5a6.5a6.5a6.5a6.5a6.5a8.d10.d10.d7.e2.j2.e18.e41.5a6.5a6.5a6.5a6.5a6.5a6.5a41.d10.d10.d10.e63.5a6.5a6.5a6.5a6.5a6.5a6.5a52.d10.d10.e10.e52.5a6.5a6.5a6.5a6.5a6.5a63.d10.d10.e63.5a6.5a6.5a6.5a6.5a85.e10.e63.5a6.5a6.5a6.5a6.5a96.e74.5a6.5a6.5a355.",
		raptor_jaws = "-2 -2 -4 5 5 9 1.6929 1.0515 3.4077|6.3c2.h.h2.h.h12.3c.2h.2h16.3c.2hk2h16.3c.2hk2h16.3c.2hk2h16.3c2.3c2.3k17.3c2.3k17.3c2.3k17.3c2.3c6.",
		raptor_left_arm = "-2 -4 -6 5 9 13 1.8206 2.7902 4.6100|46.l49.3l44.l2.3l42.3b2.3b37.3b2.3b3.b33.bjb2.bdb2.3b3.2a3.3a3.2a11.j4.jb3.bdb2.bjb3.3a2.3a2.3a11.j4.d4.d2a3.ja3.3a2.3a2.3a11.e4.d4.j28.e10.e4.e33.e4.e79.",
		raptor_left_leg = "-3 -10 -5 7 21 11 2.4441 6.7354 4.3045|l2.l2.l140.l2.l2.l3.l.l137.l3.2lclc2lclclclc11.h38.4a3.4a3.4a3.4a3.4a51.11ch2c.3a2h31.3b4.3b3.a3b3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a23.11c2hc.3aha17.3b4.3b4.3b4.3b3.a3b3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a24.5a2.5a2.5a3.3e4.3b4.3b4.3b4.3b4.3b3.a3b3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a24.5a2.5a2.5a3.3e4.3b4.3b4.3b4.3b4.3b3.a3b3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a24.5a2.5a2.5a3.3e4.3e4.3b4.3b4.3b4.3b3.a3b3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a24.5a2.5a2.5a3.3b4.3e4.3b4.3b24.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a24.5a2.5a2.5a3.3b4.3e52.4a3.4a3.4a3.4a3.4a3.4a122.4a3.4a3.4a23.",
		raptor_right_arm = "-2 -4 -6 5 9 13 1.8206 2.7902 4.6100|48.l47.3l42.l4.3l42.3b2.3b37.3b2.3b3.b33.bjb2.bdb2.3b2.2a2.3a2.2a16.j3.bj2.bdb2.bjb.3a2.3a2.3a15.j4.d2.2ad2.aj2.3a2.3a2.3a15.e4.d4.j30.e8.e4.e35.e4.e75.",
		raptor_right_leg = "-3 -10 -5 7 21 11 2.4441 6.7354 4.3045|l2.l2.l140.l2.l2.l3.l.l137.l3.2lclc2lclclclc9.h41.4a3.4a3.4a3.4a3.4a50.9ch4c.2h3a31.3b4.3b4.3ba3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a22.8c2h4c.ah3a17.3b4.3b4.3b4.3b4.3ba3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a23.5a2.5a2.5a3.3e4.3b4.3b4.3b4.3b4.3b4.3ba3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a23.5a2.5a2.5a3.3e4.3b4.3b4.3b4.3b4.3b4.3ba3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a23.5a2.5a2.5a3.3e4.3e4.3b4.3b4.3b4.3b4.3ba3.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a23.5a2.5a2.5a3.3b4.3e4.3b4.3b25.4a3.4a3.4a3.4a3.4a3.4a3.4a3.4a23.5a2.5a2.5a3.3b4.3e53.4a3.4a3.4a3.4a3.4a3.4a122.4a3.4a3.4a22.",
		raptor_tail = "-5 -7 -12 11 15 25 4.0000 4.5793 9.8689|15.3a8.3a8.3a8.3a8.3a118.3a8.3a8.3a8.3a8.3a118.3a8.3a8.3a8.3a8.3a118.3a8.3a8.3a8.3a8.3a118.3a8.3a8.3a8.3a8.3a118.3a8.3a8.3b8.3b8.bdb9.d10.d97.3a8.3b8.3b8.3b8.bdb9.d10.d108.3b8.3b8.3b8.3b9.d10.e10.e97.3b8.3b8.3b8.3b129.3b8.3b8.3b8.3b9.d10.d119.3b8.3b8.ada9.d10.d119.3b8.3a8.ada8.ada9.e10.e119.3a8.3a8.3a9.a130.3a8.3a8.ada8.ada140.ada8.ada8.ada141.d9.ada8.aea152.a9.3a9.a153.a9.3a8.d2j162.3j8.jdj161.j2d2j170.jdj2d2j7.j149.4ej4e5.3j158.e2.5e2.e168.e.e.e179.",
	},
}
