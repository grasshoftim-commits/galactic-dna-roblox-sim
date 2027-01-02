--!strict
-- The same shape as in Plates as coarse cells, see BrickGrid. Made by the workshop.
return {
	width = 0.39856,
	palette = {
		"d0301a",
		"f0a020",
		"8a1420",
		"17131c",
		"ffe850",
		"ff9a1c",
		"e8641c",
		"e6d8b0",
	},
	glow = { 5, 6 },
	exact = true,
	face = 5,
	pieces = {
		fire_phoenix_body = "-4 -6 -5 9 13 11 2.8080 4.0231 4.2823|57.3b5.a3ba4.5a86.3b5.a3ba4.5b4.a3ba4.5a68.3b5.a3ba4.5b4.a3ba4.a3ba4.5a4.5a41.3b5.a3ba4.2cb2c4.2cb2c4.a3ba4.a3ba4.a3ba4.5a4.5a40.a3ba4.5b4.a3ba4.a3ba4.a3ba4.a3ba4.a3ba4.5a4.5a40.5b4.a3ba4.a3ba4.a3ba4.a3ba4.5a4.5a4.5a4.5a40.a3ba4.a3ba4.a3ba4.a3ba4.5a4.5a4.5a4.5a4.5a40.5a4.a3ba4.a3ba4.5a4.5a4.5a4.5a4.5a49.5a4.5a4.5a4.5a4.5a4.5a67.5a4.5a4.5a4.5a4.5a4.5a85.5a4.5a65.",
		fire_phoenix_head = "-4 -9 -7 9 19 15 2.9998 5.9019 5.6760|76.b169.3b7.b160.3b6.dbd6.3b150.3b6.3b5.d3bd4.2d.2d3.d5.d120.5a4.a3ba4.a3ba3.ed3bde2.e2da2de2.d2.f2.d5.f114.5a4.5a4.5a4.5a4.5a6.e8.f8.f88.3a6.3a5.5a4.5a4.5a4.5a4.5a6.e8.e8.f8.f8.f52.3a6.3a6.3a6.3a5.5a4.5a4.5a4.5a4.2af2a6.f8.e8.e8.f8.f43.3a6.3a6.3a6.3a6.3a5.5a4.5a4.5a4.5a4.2ae2a6.e8.f8.e8.e8.e43.3a6.3a6.3a6.3a6.3a6.3a6.3a25.e8.e8.e8.f8.e8.e43.3a6.3a6.3a6.3a6.3a6.3a34.e8.e8.e8.f8.f52.3a6.3a6.3a6.3a6.3a52.e8.e8.e8.f61.3a6.3a79.e8.e170.e211.",
		fire_phoenix_jaws = "-1 0 -2 3 1 5 0.8800 0.3292 1.2203|3.9b3.",
		fire_phoenix_left_leg = "-2 -7 -3 5 15 7 1.9758 4.4814 2.3753|2.h72.h.h.hb.h.b70.5b32.a38.3b2.3b2.3f2.3f3.b4.b8.3a2.3a2.3a2.3a2.3a17.3b2.3b2.3f2.3f3.b4.b8.3a2.3a2.3a2.3a2.3a18.b39.a3.3a2.3a2.3a18.b67.",
		fire_phoenix_left_wing = "-13 -9 -6 26 19 13 9.2261 6.2152 4.9871|230.b492.2b23.4b21.4b22.3b22.2b366.2b23.3b22.3b22.4b21.4b21.4b21.5b20.6b20.2b265.b24.b25.2a23.3a22.3b22.3b22.4b21.3b22.3b23.2b21.b.3b21.b216.2a23.3a23.a49.2b23.b2g23.3g22.b3g20.4b20.4ba17.6b22.4b163.2a23.3a23.a75.2g23.3g23.2g45.b2.ba17.2b.3b3a14.5b.2bg2a16.7b23.3b137.2a24.a75.2g23.3g23.2g48.2a22.4a14.2b.2b.b2ga15.5b2a3g16.4b3.g20.3b242.2g24.g18.f.f25.2f3a21.2f3a20.3ga15.2b.g3a3g15.a2b2g3ag19.3g282.4f.f2.f20.4f.2f21.f2.2f2a21.2g2a19.3a3g15.2a3g3ag16.3a2ga20.a.g258.2f.f5.f16.7f2.f21.3f28.2a19.2a2g18.3g3a2g15.4a3ga18.2a.g22.a260.5f.f20.f.2f.2f72.2g.2a.2g15.2a.2g.a19.3ag283.f25.2f.f125.2a803.",
		fire_phoenix_right_leg = "-2 -7 -3 5 15 7 1.9758 4.4814 2.3753|2.h72.h.h.hb.h.b70.5b32.a38.3b2.3b2.3f2.3f3.b4.b8.3a2.3a2.3a2.3a2.3a17.3b2.3b2.3f2.3f3.b4.b8.3a2.3a2.3a2.3a2.3a18.b39.a3.3a2.3a2.3a18.b67.",
		fire_phoenix_right_wing = "-12 -9 -6 26 19 13 9.2261 6.2152 4.9871|211.b493.2b23.4b23.4b23.3b25.2b358.2b24.3b24.3b23.4b23.4b23.4b22.5b21.6b24.2b252.b26.b24.2a24.3a24.3b24.3b23.4b24.3b23.4b24.2b24.3b.b25.b197.2a24.3a25.a52.2b24.g2b23.3g23.3gb24.4b23.a4b24.6b20.4b143.2a24.3a24.2a78.2g24.3g24.2g52.ab2.b21.3a3b.2b18.2ag2b.5b18.7b19.3b118.2a25.a78.2g24.3g24.2g52.2a24.4a24.a2gb.2b.2b17.3g2a5b18.g3.4b21.3b221.2g25.g30.f.f19.2a.2f21.3a2f23.a3g23.3g3ag.2b18.g3a2g2ba21.3g278.f2.f.4f16.2f.4f17.2a2f2.f20.2a2g23.3g3a22.g3a3g2a21.a2g3a24.2a249.f5.f.2f16.f2.7f18.3f19.2a27.2g2a22.2g3a3g21.a3g4a22.g.2a25.a252.f.5f18.2f.2f.f69.2g.2a.g23.a3g.2a22.g3a284.f22.f.2f127.g.2a781.",
		fire_phoenix_tail = "-5 -5 -10 11 11 21 4.0000 3.3375 7.7253|202.3a8.3a8.3a96.3a8.3a8.3a85.3a7.5a7.3a8.3a83.7a5.5b7.3a83.a5.a4.ag5a5.5b92.2ag2ag3a15.5b81.2ag2a2g2a6.a10.b8.b3.b70.a.g3ag.a4.g.a.g18.3b7.b3.b61.g.a.g6.g.a.g29.3b75.a40.b2.b2.b106.b6.2b2.b2.2b104.3b5.2b5.2b104.3b4.f2b4.3bf103.3f4.3f5.3f100.f3.f3.f2.f7.f100.2f7.2f104.f5.2f7.2f104.f5.f9.f297.",
	},
}
