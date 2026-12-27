extends RefCounted
## Shared PBR material library. The average column stores measured sRGB scan means.
const SCANS := {
    "concrete_floor_worn_001": ["565754",3.0], "concrete_wall_006": ["5b5045",2.0],
    "concrete_floor_damaged_01": ["4e4335",5.0], "blue_plaster_weathered":["87a5a0",2.0],
    "concrete_slab_wall_02":["7c776f",2.10], "asphalt_04":["85817e",4.04],
    "box_profile_metal_sheet":["6a2617",2.4], "denim_fabric_04":["4a6886",.72],
    "brown_leather":["512d10",.7], "fine_grained_wood":["423021",1.7],
    "metal_plate_02":["54493e",2.0], "wood_planks_dirt":["735a45",1.61],
    "dark_wood":["5d2b18",1.83], "rough_wood":["6b6257",1.63],
    "grey_tiles":["6e6049",2.2], "plywood":["7e6140",2.44],
    "old_linoleum_flooring_01":["b0834f",1.85], "sparse_grass":["4f3d15",2.0],
    "peeling_painted_wall":["966c5d",1.8], "rusty_painted_metal":["6d3c2c",1.72],
    "painted_plaster_wall":["aba3a0",2.0], "gravel_ground_01":["938369",2.5],
}
# Color, roughness, metal fraction, scan, normal weight, shader family, optional tile size.
const RECIPES := {
    "cement":["afa99d",.69,0,"concrete_wall_006",.60,5,3.41],
    "foundation":["868780",.8,0,"concrete_floor_damaged_01",.78,5],
    "curb":["96938a",.61,0,"concrete_wall_006",.61,5],
    "fence":["948f85",.72,0,"concrete_slab_wall_02",.71,5,2.57],
    "limestone":["b4afa2",.64,0,"concrete_floor_worn_001",.33,5],
    "walk":["959692",.65,0,"concrete_floor_damaged_01",.69,2],
    "asphalt":["585959",.58,0,"asphalt_04",.81,1],
    "industrial_floor":["8e8c84",.52,0,"concrete_floor_damaged_01",.54,7],
    "industrial_wall":["bcb9ae",.73,0,"concrete_wall_006",.5,4,3.71],
    "office":["c8c5b9",.74,0,"painted_plaster_wall",.39,3,2.48],
    "plaster":["d0cfc5",.79,0,"painted_plaster_wall",.38,5],
    "terrazzo":["aaa79e",.505,0,"concrete_floor_worn_001",.44,7],
    "tile":["babab1",.35,0,"grey_tiles",.59,7],
    "lino":["ae9570",.48,0,"old_linoleum_flooring_01",.55,7],
    "grass":["626236",.85,0,"sparse_grass",.76,0],
    "soil":["76664d",.77,0,"gravel_ground_01",.76,7],
    "siding":["606d72",.53,.34,"box_profile_metal_sheet",.83,5,2.16],
    "roof":["524740",.85,.04,"box_profile_metal_sheet",.66,0,1.89],
    "structural":["526060",.58,.37,"metal_plate_02",.24,6],
    "iron":["574b3b",.64,.69,"metal_plate_02",.62,6],
    "sill":["818780",.47,.64,"metal_plate_02",.56,6],
    "shutter":["777d79",.48,.29,"metal_plate_02",.34,6],
    "oxide":["804535",.702,.18,"rusty_painted_metal",.56,6,2.57],
    "cargo":["425461",.58,.25,"rusty_painted_metal",.51,6],
    "steel":["555d60",.46,.73,"metal_plate_02",.29,6],
    "zinc":["9ba29e",.484,.72,"metal_plate_02",.21,6],
    "frame":["373f41",.465,.37,"metal_plate_02",.19,6],
    "blinds":["b7b6aa",.49,.21], "trim":["272c2e",.49,.21],
    "blue":["435b62",.55,.25,"blue_plaster_weathered",.19,6],
    "red":["963e32",.56,.18,"peeling_painted_wall",.18,6],
    "yellow":["d89933",.53,.21,"peeling_painted_wall",.28,8],
    "paintwhite":["c9c4af",.66,0,"painted_plaster_wall",.24,8],
    "rust":["78412e",.72,.51,"rusty_painted_metal",.38,6],
    "bark":["493e34",.89,0,"rough_wood",.78,0],
    "wood":["a88762",.73,0,"wood_planks_dirt",.61,0],
    "agedwood":["9f8c71",.69,0,"rough_wood",.51,0],
    "laminate":["ac906a",.51,0,"fine_grained_wood",.18,0],
    "walnut":["794c31",.44,0,"dark_wood",.28,0],
    "ply":["c69e74",.76,0,"plywood",.53,0,1.19],
    "cardboard":["a48153",.835,0,"plywood",.28,0,.92],
    "carton":["be9c70",.827,0,"plywood",.17,0,1.3],
    "mat":["363737",.94,0,"denim_fabric_04",.717,0],
    "fabric":["4d5a5b",.92,0,"denim_fabric_04",.55,0],
    "leather":["483b30",.57,0,"brown_leather",.47,0],
    "ceramic":["cbc9b9",.27,0], "white":["c9c6ba",.38,.04],
    "mirror":["b9b8ad",.125,.95], "cabinet":["929a92",.47,.25,"metal_plate_02",.12,6],
    "duct":["9ea29b",.47,.65], "sprinkler":["8b3a27",.46,.254],
    "chrome":["b6b9b1",.224,.92], "screen":["151b1d",.204,.19],
    "conduit":["959789",.46,.51],"baseboard":["424642",.59,.11],
    "led":["aaa443",.32,.16],"rubber":["1b1e1f",.86,0],
    "tape":["9e7947",.26,0],"joint":["1e2223",.84,0],
    "paper":["d7d4c5",.82,0],"folder":["c2a66f",.659,0],"print":["484240",.8,0],
    "truss":["5c5148",.81,.12],"far":["797976",.8,0],"keycap":["424547",.74,0],
    "shrink":["9b9c8e",.315,.075],"binblue":["354a53",.47,0],
    "rack":["b66129",.51,.18],"waterblue":["596d78",.164,.072],
    "olive":["63673a",.88,0],"straw":["86804a",.91,0],
}

var library: Dictionary
var materials := {}
const TARGET := "res://assets/materials/"

func _init(lib: Dictionary):
    library = lib

func fetch(key: String) -> Material:
    if materials.has(key):
        return materials[key]
    var mat: Material = _make(key)
    mat.resource_name = key.capitalize()
    var path := TARGET + key + ".tres"
    assert(ResourceSaver.save(mat, path) == OK)
    mat.take_over_path(path)
    materials[key] = mat
    return mat

func _make(key: String) -> Material:
    var shader := ShaderMaterial.new()
    if key == "canopy":
        shader.shader = load("res://shaders/materials/alder.gdshader")
        shader.set_shader_parameter("leaves", load("res://assets/decals/alder.png"))
        return shader
    if key == "glass" or key == "skylight":
        shader.shader = load("res://shaders/materials/glazing.gdshader")
        shader.set_shader_parameter("residue", load("res://assets/decals/weather.png"))
        shader.set_shader_parameter("roof", key == "skylight")
        return shader
    if key in ["sign","road_sign","exit_sign"]:
        shader.shader = load("res://shaders/materials/print.gdshader")
        shader.set_shader_parameter("ink", load("res://assets/decals/site_atlas.png"))
        shader.set_shader_parameter("weather", load("res://assets/decals/weather.png"))
        shader.set_shader_parameter("glow", 1.27 if key=="exit_sign" else .035)
        shader.set_shader_parameter("distress", 1.0 if key=="road_sign" else .16)
        return shader
    assert(RECIPES.has(key), "Unknown material " + key)
    var spec: Array = RECIPES[key]
    if spec.size() == 3:
        var plain := StandardMaterial3D.new()
        plain.albedo_color = Color(spec[0])
        plain.roughness = spec[1]
        plain.metallic = spec[2]
        if key in ["olive","straw"]:
            plain.cull_mode = BaseMaterial3D.CULL_DISABLED
        return plain
    var scan_id: String = spec[3]
    var scan: Array = SCANS[scan_id]
    var files: Array = library[scan_id]
    shader.shader = load("res://shaders/materials/field_surface.gdshader")
    for i in files.size():
        shader.set_shader_parameter(["base_map","normal_map","orm_map","height_map"][i],load(files[i]))
    shader.set_shader_parameter("pigment",Color(spec[0]))
    shader.set_shader_parameter("average",Color(scan[0]))
    shader.set_shader_parameter("rough",float(spec[1]))
    shader.set_shader_parameter("metal",float(spec[2]))
    shader.set_shader_parameter("relief",spec[4])
    shader.set_shader_parameter("family",spec[5])
    shader.set_shader_parameter("tile_m",spec[6] if spec.size()>6 else scan[1])
    shader.set_shader_parameter("weather",load("res://assets/decals/weather.png"))
    if key in ["carton","cardboard"]:
        shader.set_shader_parameter("kraft",true)
    if key == "industrial_floor":
        shader.set_shader_parameter("sorting_floor",true)
    if spec[5] in [1,2]:
        shader.set_shader_parameter("basins",load("res://assets/decals/catchment.png"))
    return shader
