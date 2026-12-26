class_name Tema
## Paleta e cenário de cada pista.
const T := {
	"costa": {"topo": "0a7fe0", "meio": "2fc4ee", "hor": "fff0b8", "nuvem": "ffffff", "nsomb": "9fdcf2", "cob": 0.50, "sol": [0.45, 0.62, -0.5], "sol_cor": "fff1d6", "luz": 1.12, "amb": 0.52, "ga": "58b32e", "gb": "8fd63c", "rocha": "b9a27c", "faixas": 1.0,
		"asf": "55505f", "agua": "0f9fd6", "raso": "4fe0dc", "nivel": -3.2, "zeb": "ff4b4b", "muro": "dfe5ee", "monte": "2f9fc4", "serra": 60.0, "estilo": "costa", "neb": 0.0012},
	"serra": {"topo": "3f4fd8", "meio": "8f8cf5", "hor": "ffd9b0", "nuvem": "fff4e0", "nsomb": "c9a9e0", "cob": 0.55, "sol": [-0.6, 0.38, -0.5], "sol_cor": "ffe0b0", "luz": 1.15, "amb": 0.5, "ga": "3f9a54", "gb": "7cc455", "rocha": "8b8478", "faixas": 1.0,
		"asf": "504c60", "agua": "3f86a8", "raso": "7cc4cc", "nivel": -7.0, "zeb": "2f7bff", "muro": "cfd6df", "monte": "6a5fc4", "serra": 230.0, "estilo": "pinheiro", "neb": 0.0016},
	"canion": {"topo": "5a1f9a", "meio": "ff4b7a", "hor": "ffb52e", "nuvem": "ffd27a", "nsomb": "e0508a", "cob": 0.46, "sol": [0.3, 0.20, -0.8], "sol_cor": "ffb070", "luz": 1.25, "amb": 0.50, "ga": "e0702a", "gb": "ffa040", "rocha": "a04a2c", "faixas": 0.0,
		"asf": "5a4a5c", "agua": "", "raso": "", "nivel": -50.0, "zeb": "ffc21a", "muro": "e7cfb4", "monte": "a8326a", "serra": 150.0, "estilo": "deserto", "neb": 0.0014},
	"neon": {"topo": "0b0530", "meio": "3a12a0", "hor": "ff2f92", "nuvem": "5a2ac0", "nsomb": "2a1470", "cob": 0.40, "sol": [-0.4, 0.55, 0.4], "sol_cor": "9db4ff", "luz": 0.6, "amb": 0.62, "ga": "1b2036", "gb": "242a48", "rocha": "30365a", "faixas": 0.0,
		"asf": "3a3358", "agua": "", "raso": "", "nivel": -50.0, "zeb": "ff2f92", "muro": "2a3050", "monte": "2a1070", "serra": 40.0, "estilo": "cidade", "neb": 0.0020, "noite": 1.0, "ac1": "16d8ff", "ac2": "ff2f92"},
	"neve": {"topo": "2f6fe0", "meio": "7fd0ff", "hor": "ffe0f0", "nuvem": "ffffff", "nsomb": "b0d0f5", "cob": 0.48, "sol": [0.6, 0.34, -0.4], "sol_cor": "fff0dc", "luz": 0.95, "amb": 0.5, "ga": "d6e6fa", "gb": "f4f8ff", "rocha": "8896b0", "faixas": 0.0,
		"asf": "5f6078", "agua": "8fd0ea", "raso": "d5f3fb", "nivel": -5.0, "zeb": "ff4b8b", "muro": "eef3fa", "monte": "8fb4f0", "serra": 240.0, "estilo": "neve", "neb": 0.0016, "neve": 1.0},
	"selva": {"topo": "0f8f9a", "meio": "4fd0a8", "hor": "f4f7a0", "nuvem": "f4ffe6", "nsomb": "8fd8b8", "cob": 0.52, "sol": [0.5, 0.6, 0.3], "sol_cor": "fff3cf", "luz": 1.0, "amb": 0.55, "ga": "1f9a4a", "gb": "6cc93a", "rocha": "6a6a55", "faixas": 0.6,
		"asf": "4c5058", "agua": "2a7f7a", "raso": "5cc0a0", "nivel": -5.5, "zeb": "ffc21a", "muro": "cfd8cc", "monte": "1f8f7a", "serra": 130.0, "estilo": "selva", "neb": 0.0026},
}
static func de(id: String) -> Dictionary: return T[id]
