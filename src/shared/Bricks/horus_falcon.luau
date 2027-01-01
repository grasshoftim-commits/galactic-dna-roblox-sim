--!strict
-- The same shape as in Plates as coarse cells, see BrickGrid. Made by the workshop.
return {
	width = 0.41109,
	palette = {
		"8a5426",
		"f0dcae",
		"2040a8",
		"e0a020",
		"50f0f0",
		"17131c",
		"ff6a2a",
		"e6d8b0",
	},
	glow = { 5, 7 },
	exact = true,
	face = 7,
	pieces = {
		horus_falcon_body = "-4 -6 -6 9 13 13 3.1320 4.3043 4.6190|174.3b5.a3ea4.c3ec4.c3ec4.5d68.3b5.a3ba4.2be2b4.c3ec4.2ce2c4.5d59.3b5.5b4.5b4.5b4.a3ba4.5c4.5d4.5d40.a3ba4.2cb2c4.2cb2c4.a3ba4.a3ba4.a3ba4.5c4.5c4.5d31.5a4.5b4.c3bc4.a3ba4.a3ba4.a3ba4.a3ba4.5c4.5c4.5d22.b3.b4.2ba2b4.5b4.a3ba4.a3ba4.a3ba4.a3ba4.5a4.5a4.5c4.5d31.5a4.a3ba4.a3ba4.a3ba4.a3ba4.5a4.5a4.5a4.5a40.5a4.a3ba4.a3ba4.a3ba4.5a4.5a4.5a4.5a4.5a40.5a4.5a4.5a4.5a4.5a4.5a4.5a4.5a49.5a4.5a4.5a4.5a4.5a4.5a4.5a76.5a4.5a4.5a173.",
		horus_falcon_head = "-4 -6 -6 9 13 13 3.4089 4.3552 5.1188|67.d8.d107.d7.3d7.d98.d7.fdf6.fdf99.c4.c3dc4.g3dg4.2f.2f3.3f.3f8.f65.2c4ac2.ca3dac2.2f3d2f2.3fa3f2.3fa3f2.f5.f57.5a4.5a4.5a3.b5ab2.f5af2.f5af2.f5.f39.5a4.5a4.5a4.5a4.5a3.b5ab3.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a4.5a3.b5ab3.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a4.5a3.b5ab3.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a4.5a4.5a4.5a4.5a31.5a4.5a4.5a4.5a4.5a4.5a67.5a4.5a4.5a4.5a94.5a4.5a74.",
		horus_falcon_jaws = "-1 -1 -2 3 3 5 1.0000 0.3740 1.3867|12.3d6.3d6.3d12.",
		horus_falcon_left_leg = "-3 -6 -4 7 13 9 2.3992 4.4057 2.8843|94.h88.h.h.h86.5d2.5d39.a40.3d4.3d4.3e4.3e4.3d4.3d11.3a4.3a4.3a4.3a4.3a11.3d4.3d4.3e4.3e4.3d4.3d11.3a4.3a4.3a4.3a4.3a11.3d4.3d5.e5.3e26.a5.3a4.3a4.3a4.3a12.d6.d61.3a4.3a100.",
		horus_falcon_left_wing = "-14 -10 -3 26 16 13 8.6886 3.8428 2.7302|204.d414.3d22.4d21.3d22.3d287.2d23.3d23.2d22.3dc21.4d21.4d21.5d20.6d20.2d238.2c23.3c22.d2c22.4d21.4d21.3d22.4d21.3d20.6d21.d138.2c23.3c23.c49.d25.2e23.3e21.2d21.5d17.6d.2d17.5d24.2d86.c24.3c23.2c73.3e23.3e23.e23.2c18.2d.d4c14.8de2c15.6d22.6d187.2e23.3e47.2c22.4c17.2d2.2e2c14.5d2c3e16.2d2.3ce18.4d191.2e24.e47.4c20.3e2c18.3c3e17.2de3ce16.3c3ec264.3c21.2e3c18.3c2e18.3e3ce16.3c3ec18.4c291.2e19.2e3c2e16.2c3e2c18.4ce21.c312.c.2e.2c18.3ce22.c363.c700.",
		horus_falcon_right_leg = "-3 -6 -4 7 13 9 2.3992 4.4057 2.8843|94.h88.h.h.h86.5d2.5d39.a40.3d4.3d4.3e4.3e4.3d4.3d11.3a4.3a4.3a4.3a4.3a11.3d4.3d4.3e4.3e4.3d4.3d11.3a4.3a4.3a4.3a4.3a11.3d4.3d5.e5.3e26.a5.3a4.3a4.3a4.3a12.d6.d61.3a4.3a100.",
		horus_falcon_right_wing = "-11 -10 -3 26 16 13 8.6886 3.8428 2.7302|185.d414.3d23.4d24.3d24.3d280.2d24.3d24.2d24.c3d23.4d23.4d22.5d21.6d24.2d226.2c24.3c24.2cd23.4d23.4d24.3d23.4d24.3d23.6d24.d119.2c24.3c25.c53.d24.2e24.3e26.2d24.5d21.2d.6d21.4d22.2d67.c24.3c24.2c78.3e23.3e25.e26.2c24.4cd.2d19.2ce7d21.6d18.6d169.2e24.3e52.2c24.4c23.2c2e2.2d20.3e2c5d18.e3c2.2d22.4d167.2e25.e52.4c23.2c3e23.3e3c22.e3ce2d22.c3e2c247.3c23.3c2e24.2e3c22.e3c3e22.c3e3c23.4c24.c250.2e24.2e3c2e22.2c3e2c22.e4c25.c304.2c.2e.c23.e3c25.c363.c677.",
		horus_falcon_sun = "-4 -5 -1 9 11 3 3.5876 3.3383 0.5900|11.2c.c95.2c.2c3.2c3d2c2.cd3edc.3d3e6d3e3dc.d3ed.2c2.3d2.c.e2.d2.e40.3d5.2d.2d4.d3.d4.d3.d4.d3.d5.3d7.d22.",
		horus_falcon_tail = "-4 -4 -5 9 9 11 2.9759 2.7074 3.7057|129.3a6.3a6.3a51.3a6.3a6.3a6.3a51.3a5.c3ac4.c3ac5.3a50.c3ac4.c3ac5.3a58.cec2e2c65.cec2e2c66.e2c2e6.c62.c8.c220.",
	},
}
