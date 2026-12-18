extends RefCounted

# Repères au sol partagés par le décor, les habitants et la carte.
const PORTES := {"isai": Vector3(0, 0, 12), "atelier": Vector3(-10, 0, 0), "voisine": Vector3(10, 0, 0)}
const NORMALES := {"isai": Vector3.FORWARD, "atelier": Vector3.RIGHT, "voisine": Vector3.LEFT}
const CENTRES := {"isai": Vector3(100, 0, 0), "atelier": Vector3(130, 0, 0), "voisine": Vector3(160, 0, 0)}
const TROUPEAU := Vector3(0, 0, -17)
const LION := Vector3(0, 0, -27)
const PUITS := Vector3.ZERO
