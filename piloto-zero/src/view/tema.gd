class_name Tema
## Paleta e cenário de cada pista.
const T := {
	"costa": {"topo": "1d6fd8", "meio": "5fb4f2", "hor": "d6efff", "nuvem": "ffffff", "nsomb": "a9c4e2", "cob": 0.50, "sol": [0.45, 0.62, -0.5], "sol_cor": "fff1d6", "luz": 1.12, "amb": 0.52, "ga": "4f9a34", "gb": "74b545", "rocha": "b9a27c", "faixas": 1.0,
		"asf": "474a52", "agua": "1b86c9", "raso": "46c6dc", "nivel": -3.2, "zeb": "e02a2a", "muro": "dfe5ee", "monte": "8fb7d0", "serra": 60.0, "estilo": "costa", "neb": 0.0012},
	"serra": {"topo": "2f62b8", "meio": "88b6e4", "hor": "f2dfc8", "nuvem": "fff6ea", "nsomb": "a7adc9", "cob": 0.55, "sol": [-0.6, 0.38, -0.5], "sol_cor": "ffe0b0", "luz": 1.15, "amb": 0.5, "ga": "4f8f3c", "gb": "7aa548", "rocha": "8b8478", "faixas": 1.0,
		"asf": "4b4f59", "agua": "3f86a8", "raso": "7cc4cc", "nivel": -7.0, "zeb": "1f62d6", "muro": "cfd6df", "monte": "6f86b8", "serra": 230.0, "estilo": "pinheiro", "neb": 0.0016},
	"canion": {"topo": "3a2f8a", "meio": "e0668a", "hor": "ffc27a", "nuvem": "ffd9a8", "nsomb": "a8588a", "cob": 0.46, "sol": [0.3, 0.20, -0.8], "sol_cor": "ffb070", "luz": 1.25, "amb": 0.50, "ga": "c9703a", "gb": "e09a55", "rocha": "a04a2c", "faixas": 0.0,
		"asf": "4c4a4e", "agua": "", "raso": "", "nivel": -50.0, "zeb": "f2a01e", "muro": "e7cfb4", "monte": "b05a6a", "serra": 150.0, "estilo": "deserto", "neb": 0.0014},
	"neon": {"topo": "070718", "meio": "1c1546", "hor": "5a2a78", "nuvem": "3b2f70", "nsomb": "191538", "cob": 0.40, "sol": [-0.4, 0.55, 0.4], "sol_cor": "9db4ff", "luz": 0.6, "amb": 0.62, "ga": "1b2036", "gb": "242a48", "rocha": "30365a", "faixas": 0.0,
		"asf": "363a4a", "agua": "", "raso": "", "nivel": -50.0, "zeb": "ff2f92", "muro": "2a3050", "monte": "2a2158", "serra": 40.0, "estilo": "cidade", "neb": 0.0020, "noite": 1.0, "ac1": "16d8ff", "ac2": "ff2f92"},
	"neve": {"topo": "3f7fd0", "meio": "9ccbf0", "hor": "f4f0ff", "nuvem": "ffffff", "nsomb": "b8c6e4", "cob": 0.48, "sol": [0.6, 0.34, -0.4], "sol_cor": "fff0dc", "luz": 0.95, "amb": 0.5, "ga": "dfe9f6", "gb": "f5f9ff", "rocha": "8896b0", "faixas": 0.0,
		"asf": "555c6b", "agua": "8fd0ea", "raso": "d5f3fb", "nivel": -5.0, "zeb": "1f8fe0", "muro": "eef3fa", "monte": "b5c8e6", "serra": 240.0, "estilo": "neve", "neb": 0.0016, "neve": 1.0},
	"selva": {"topo": "3a6f8c", "meio": "8fb9bc", "hor": "dfe9d0", "nuvem": "eef2ec", "nsomb": "8da3a8", "cob": 0.66, "sol": [0.5, 0.6, 0.3], "sol_cor": "fff3cf", "luz": 1.0, "amb": 0.55, "ga": "2f7d3a", "gb": "4f9c3f", "rocha": "6a6a55", "faixas": 0.6,
		"asf": "464b50", "agua": "2a7f7a", "raso": "5cc0a0", "nivel": -5.5, "zeb": "f2c11e", "muro": "cfd8cc", "monte": "5e9184", "serra": 130.0, "estilo": "selva", "neb": 0.0026},
}
static func de(id: String) -> Dictionary: return T[id]
