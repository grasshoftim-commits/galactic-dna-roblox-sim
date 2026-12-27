--!strict
-- Made by the workshop from the textured meshes; see BrickGrid.
return {
	width = 0.2245,
	palette = {
		"007671",
		"d3ccb8",
		"ab0b00",
		"c7ba35",
		"31afad",
		"06251c",
		"61695b",
		"005950",
		"a6a695",
		"7e0500",
		"0c9c94",
	},
	glow = {},
	pieces = {
		spark_gecko_body = "-3 -7 -9 7 15 19 1.2500 2.5050 3.8530|43.5b2.5b2.5b2.5a2.5a2.5a58.5b.9b3.4b3.2b2a3.4a3.a.6a51.5b2.5b.2b3.3b5.2b5.ba5.2a5.8a43.5b2.5b2.b3.b.2b3.3b5.2b5.ba5.2a5.4ad3a43.5b2.b3.b2.b3.b.gb3.bgf5.2f5.fk5.ke5.3e3d2e2.3d38.5b2.b3.b2.b3.b.hg3.g2h5.he5.ae5.2e5.3ed.d2e2.3d5.d32.5b2.b3.b2.b3.b.eb3.k2e5.2e5.2e5.ef5.2f2dh2df.5d4.d6.d25.5b2.5b2.b3.b.ek3.k2e5.2e5.2e5.2e.dhdk2e5de.2d.2d44.5a.7aea3.2ae5.2e5.2e5.ekad3ae.2d.2d2.2d.2d2.2d.2d30.5a2.5a.7ak5.ke5.2e5.2ea3hdekd4ae50.a3ba.2a3.4a3.2ak5.ke5.2ekha2he3dh2dk.2d.2d44.a6.a3ba.2a3.2aka3.2aka3.a2e5.e2khahke.2d.2d2.2d.2d2.2d.2d37.a3ba2.a3.a2.a3.a2.e3.k.ek3.k.2kadak2e2kd2ke50.5b2.4ba2.e3.e2.k3.a2.e3.e2.e3ae2.a3d5.d53.4be2.e3.e2.e3.e2.e3.e2.ed.de2.a3da65.e4a2.e3.e2.e3.e2.e3.e2.k3dk3.3d5.d53.5a2.5a2.e3.e2.e3.e2.e3ke2.2kd2k4.d67.5a2.5a2.5e2.5e88.a4.5e78.",
		spark_gecko_head = "-5 -5 -4 11 11 9 2.1090 1.8650 1.9200|2.7e4.7e4.kb5e5.b3.i6.5b5.k5bk4.6ek4.7k4.7k26.7e4.e5.e4.kcj2hck15.b5ib4.bi3jib3.2d5.fd.d2f5.2fd.f7kd3.2a3.2a15.7e4.e5.e4.7c4.7c4.bi3.ib3.d6jhd.2df5.5d8.4d.3k.3d.dah3khad14.7e4.e5.e4.k5.k4.7c14.dc4j2cd.2d7.3d9.3d7.2d.dkahaha2d4.k3.k5.7e4.e5.e4.k5.e4.7j4.7j4.7j3.da5.ad.2dk5.k4dk5.kd3.k2ak3a5.k3.k5.7e4.ha4.h4.a5.e4.j5.a4.h5.h4.h5.h4.e5.e4.e5.e4.e5.e4.2a3kak15.k5ek4.ha4.h4.a5.a4.a5.a4.a5.a4.e5.h4.e5.e4.e5.e4.e5.e4.e5ke15.7e4.2k4.k4.e5.e4.e5.e4.e5.e4.e5.e4.e5.e4.e5.e4.ah3a2h4.k6a15.2e3k2e4.2k3a2k4.7e4.7e4.7e4.7e4.7e4.7e4.3e2a2e24.",
		spark_gecko_front_left_leg = "-2 -6 -3 5 13 7 1.0580 2.2780 1.5170|4a.4a.4k51.k2ha.kf.a.kfha51.ka2h.k2.h.k2ea.3ea.3ea41.k2ah.k3a.k2.a.e2.a.2eka.3ka.3ka8.3a2.3k2.3e2.eke10.k2ah.k3a.k3a.e2.a.e2.a.e2ka.e2kfae2k2a2.e.k2.e.k2.3k2.3k15.e3a.e3a.e3a.e2.h.e2kha.2k.a2.e.a2.g.k2.g.a2.3a25.e3a.e3a.2ekha2.k2a2.e2a2.g2a2.g2a2.3a",
		spark_gecko_front_right_leg = "-2 -6 -3 5 13 7 1.0470 2.2780 1.5170|.a2ha.4a.2kak51.3hk.h2.k.a2fk51.3hk.h2.k.a2ek.a3e.a3e41.4a.h2ak.a2.k.a2.e.a2ek.a3k.4k5.3a2.k2e2.3e2.3e13.3ak.3ak.3ak.a2.e.a2.k.h3kafk2e2a2k.k.e2.k.e2.2ka2.3k18.3ak.3ak.h2ae.h2.eahakea.ak.a.e2.k.g2.h.g2.kak28.3ae.aeaeahk2e2ae2.2ae2.2ag2.2ag2.2ak2.",
		spark_gecko_hind_left_leg = "-2 -3 -2 5 7 5 0.8610 1.2910 0.8730|10a11.e2a2.eak2.e2k.2e3ae2fha.eka2.e2a2.e2a2.e.k2.e2k.2e3a2k.ha.e.a2.e.a2.e.a2.e.k2.2ek.2ek2aekfha.e.a2.2ea2.2ea2.2ek2.2ek2.e2a2.e2a2.2ea2.2ea16.",
		spark_gecko_hind_right_leg = "-2 -3 -2 5 7 5 0.8630 1.2920 0.8690|10a11.2ae2.2ak2.2ke.2a2keah2fe.ake2.2ae2.2ae2.k.e2.2ke.2a3eah.ke.a.e2.a.e2.a.e2.k.e2.k2e.2a3eahfke.a.e2.a2e2.a2e2.k2e2.3e.3ae.3ae2.3e2.a2e16.",
		spark_gecko_tail = "-6 -4 -3 13 9 7 2.7980 1.4710 1.3510|29.hg5h5.k7gk5.2g3.2g58.fh2f2hf5.3hg5h4.a7ha3.eah5.a2k2.ea7eae2.2e7.2e43.5gfg5.a2h3f2h2a2.ah7.2a2.ea7.ke2.a9ea.2a3e3.3ea56.hifh2fh3.ea2h5.h3aba2.5e2.2b2a.6ek.4a3e3.eaea2e2k7.k2e42.h3ihgh5.2aififh2a2.4ah3fh4aea.a5.a.a2e2.h5.a2.5e5.7e7.3e53.3a5.3a.eaea5.3a5e5.7e6.7e7.3e.e9.e54.2e7.e3.2e7.2e2.2e7.2e2.e9.e14.",
	},
}
