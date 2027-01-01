--!strict
-- The same shape as in Plates as coarse cells, see BrickGrid. Made by the workshop.
return {
	width = 0.45827,
	palette = {
		"2c7038",
		"1a4428",
		"c8c088",
		"e0a020",
		"50f0f0",
		"17131c",
		"ffc832",
		"f4ead0",
		"5c1020",
		"c0303a",
		"e6d8b0",
	},
	glow = { 5, 7 },
	exact = true,
	face = 7,
	pieces = {
		nile_crocodile_body = "-5 -4 -10 11 9 21 4.2400 3.3519 9.3032|14.5c6.5c83.5c6.5c6.5c6.5c60.a5ca4.a5ca4.a5ca4.a5ca4.7a38.5c5.a5ca4.a5ca4.a5ca4.a5ca4.ad3ada5.2d.2d6.d3.d17.5c5.a5ca4.a5ca4.7a4.7a4.a2da2da5.2d.2d6.d3.d17.5c5.a5ca4.a5ca4.7a4.7a4.7a5.d3.d6.e3.e17.5c5.7d4.7d4.7d4.7d4.7d38.5c5.7d4.7d4.7d4.7d4.7d5.2b.2b6.b3.b17.5c5.a5ca4.a5ca4.7a4.7a4.7a5.2b.2b6.e3.e17.5c5.a5ca4.a5ca4.a5ba4.a5ba4.a5ba38.5c5.a5ca4.a5ca4.a5ba4.a5ba4.ad3bda5.2d.2d6.d3.d17.5c5.a5ca4.a5ca4.a5ba4.a5ba4.a2db2da5.2d.2d6.d3.d17.5c6.5c6.5c6.5b6.5b6.5b6.d3.d6.e3.e17.5c6.5c6.5c6.5b6.5b6.5b39.5c5.a5ca4.a5ca4.7a4.7a4.a2ba2ba5.2b.2b6.b3.b17.5c5.7d4.7d4.7d4.7d4.7d5.2b.2b6.e3.e17.5c5.a5ca4.a5ca4.7a4.7a4.7a38.5c5.a5ca4.a5ca4.7a4.7a4.ad3ada5.2d.2d6.d3.d17.5c5.a5ca4.a5ca4.7a4.7a4.a2da2da5.2d.2d6.d3.d27.7a4.7a4.7a4.7a4.7a5.d3.d6.e3.e27.7a4.7a4.7a4.7a4.7a35.",
		nile_crocodile_front_left_leg = "-3 -4 -4 7 9 9 2.3193 3.4087 4.1012|.k.k.k58.k.k.k4.k53.2ck2c2.kck2c2.5c44.5c2.5c2.5c27.a4.3a9.4b3.4b3.4b4.3b4.3ba3.4a3.4a3.4a9.4b3.4b3.4b4.3b4.3ba3.4a3.4a3.4a9.4b3.4b3.4b4.3b4.3ba3.4a3.4a3.4a9.4b3.4b3.4b4.3b4.3ba3.4a3.4a3.4a39.3a3.4a3.4a3.4a8.",
		nile_crocodile_front_right_leg = "-3 -4 -4 7 9 9 2.3193 3.4087 4.1012|.k.k.k58.k.k.k4.k53.2ck2c2.2ckck2.5c44.5c2.5c2.5c23.a6.3a12.4b3.4b3.4b3.3b3.a3b3.4a3.4a3.4a11.4b3.4b3.4b3.3b3.a3b3.4a3.4a3.4a11.4b3.4b3.4b3.3b3.a3b3.4a3.4a3.4a11.4b3.4b3.4b3.3b3.a3b3.4a3.4a3.4a38.3a4.4a3.4a3.4a9.",
		nile_crocodile_head = "-4 -4 -10 9 9 21 4.0906 3.1073 9.1228|39.f.f59.h3ih5.3a6.3a59.h3ih5.3a6.3a60.3i6.3a6.3a59.h3ih5.3a6.3a59.h3ih5.3a6.3a59.h3ih5.3a6.3a50.h3.h5.3i6.3a6.3a50.h3.h4.h3ih5.3a6.3a59.h3ih5.3a6.3a14.2f.2f40.a3ia4.5a4.f3af3.3fa3f2.3fa3f.2f5.2f29.a3ia4.5a3.2f3a2f2.g2fa2fg2.3ad3a.f3ad3af.3a.3a21.5a4.5a4.5a4.5a3.3ad3a.f3ad3af.3a.3a21.5a4.5a4.5a4.5a3.3ad3a2.3ad3a2.3a.3a21.5a4.5a4.5a4.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a31.5a4.5a56.",
		nile_crocodile_hind_left_leg = "-3 -5 -4 7 11 9 2.3524 3.6488 3.9744|85.5k72.kc3k2.5c18.3a3.4a3.4a3.4a23.5c2.5c2.4b4.3b4.4a3.4a3.4a3.4a23.4b3.4b3.4b4.3b4.3ba3.4a3.4a3.4a23.4b3.4b3.4b4.3b4.3ba3.4a3.4a3.4a23.4b3.4b3.4b4.3b4.3ba3.4a3.4a3.3a24.4b3.4b3.4b11.4a3.4a3.4a4.a62.3a3.4a22.",
		nile_crocodile_hind_right_leg = "-3 -5 -4 7 11 9 2.3524 3.6488 3.9744|85.5k72.3kck2.5c16.3a4.4a3.4a3.4a24.5c2.5c3.4b3.3b3.4a3.4a3.4a3.4a25.4b3.4b3.4b3.3b3.a3b3.4a3.4a3.4a25.4b3.4b3.4b3.3b3.a3b3.4a3.4a3.4a25.4b3.4b3.4b3.3b3.a3b3.4a3.4a4.3a25.4b3.4b3.4b9.4a3.4a3.4a5.a60.3a4.4a23.",
		nile_crocodile_jaws = "-2 -2 -6 5 5 13 2.0520 1.5954 5.6094|6.hch2.h.h17.3c22.3j22.3j.2h.2h16.3c.2hj2h16.3c2.3j21.2hc2h21.3c.2hj2h16.3c.2hj2h16.3c2.3j17.3c2.3c22.3c22.3c6.",
		nile_crocodile_tail = "-3 -5 -10 7 11 21 2.6000 3.8996 8.9549|92.5a2.5a2.5a2.5a2.5a44.5a2.5a2.5a2.5a2.5a44.5a2.5a2.5a2.5a2.2ab2a4.b6.b32.5a2.5a2.5a2.5a2.2ab2a4.b6.b6.e19.3b3.a3ba2.5a2.5a2.5a2.5a4.b6.e6.e6.e12.3b3.a3ba2.a3ba2.a3ba2.a3ba2.2ab2a4.b33.3b4.3b4.3b3.a3ba2.a3ba4.b6.b6.e26.3b4.3b4.3b4.3b4.3b5.b6.e6.e6.e19.3b4.3b4.3b4.3b4.3b5.b40.3a4.3b4.3b4.3b5.b6.b40.3a4.3a4.3a4.aba5.b6.e6.e6.e26.3a4.3a4.3a4.3a53.3a4.3a4.aba4.aba5.b47.3a4.3a4.aba5.b6.b6.e34.a5.3a4.3a19.e6.e34.a5.3a5.a6.b6.b48.a6.a6.b6.b6.b6.e48.a6.b6.b6.e6.e48.a143.",
	},
}
