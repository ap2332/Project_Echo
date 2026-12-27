extends SceneTree
## Graphical asset compiler. All runtime meshes and materials become local Godot resources.
const Palette = preload("res://tools/build/palette.gd")
const Illumination = preload("res://tools/build/lighting.gd")
const CACHE := "res://source_assets/.build/"
const SOLIDS := "res://resources/geometry/"
const SCENE := "res://scenes/world/calder.tscn"
const DOOR = preload("res://scripts/interaction/door.gd")
const PANEL = preload("res://scripts/interaction/switch.gd")
var palette: RefCounted
var site := Node3D.new()
var data: Dictionary
var areas: Dictionary
var prototypes := {}
var batches := {}
var shapes := {}
var lightmap := LightmapGI.new()
var light_data := LightmapGIData.new()
var light_engine: RefCounted

func _initialize() -> void:
    if DisplayServer.get_name()=="headless":
        push_error("Use a graphical display to serialize MultiMesh buffers.")
        quit(1)
        return
    site.name = "Calder"
    data = JSON.parse_string(FileAccess.get_file_as_string(CACHE + "layout.json"))
    for path: String in [SOLIDS, "res://assets/materials/", "res://resources/environments/", "res://scenes/world/"]:
        DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
    palette = Palette.new(data.library)
    light_engine = Illumination.new()
    print("Reading Blender/glTF libraries")
    _read_models()
    print("Building static batches")
    attach(lightmap,site,"Skylight")
    _fabric()
    _baked_daylight()
    _physics()
    _set_dressing()
    _interaction()
    light_engine.build(self)
    _locators()
    var packed := PackedScene.new()
    var err := packed.pack(site)
    if err==OK:err=ResourceSaver.save(packed, SCENE)
    print("Saved ",SCENE," with ",site.find_children("*","",true,false).size()," nodes / ",light_data.get_user_count()," baked batches / ",palette.materials.size()," finishes, ",error_string(err))
    site.free()
    quit(err)

func v(a: Array) -> Vector3:
    return Vector3(a[0],a[1],a[2])

func axes(a: Array) -> Basis:
    return Basis(v(a[0]),v(a[1]),v(a[2])).transposed().orthonormalized()

func attach(node: Node, parent: Node, label: String) -> Node:
    node.name=label.validate_node_name()
    parent.add_child(node,true)
    node.owner=site
    return node

func area(key: String) -> Node3D:
    if not areas.has(key):
        areas[key]=attach(Node3D.new(),site,key)
    return areas[key]

func persist(r: Resource, path: String) -> void:
    var result := ResourceSaver.save(r,path,ResourceSaver.FLAG_COMPRESS)
    assert(result==OK,"Failed to save "+path+" "+error_string(result))
    r.take_over_path(path)

func _fabric() -> void:
    var stream:=FileAccess.open(CACHE+"geometry.bin",FileAccess.READ)
    for part: Array in data.parts:
        var page:=int(part[1])
        var mesh:=ArrayMesh.new()
        var title:String=part[0]+("_Daylight_%d"%page if page>=0 else "_Details")
        mesh.resource_name=title
        for key: String in part[2]:
            var spec: Array=part[2][key]
            stream.seek(int(spec[0]))
            var count:=int(spec[1])
            var f:=stream.get_buffer(count*56).to_float32_array()
            var indices:=stream.get_buffer(int(spec[2])*4).to_int32_array()
            var pts:=PackedVector3Array()
            var normals:=PackedVector3Array()
            var tangents:=PackedFloat32Array()
            var uv:=PackedVector2Array()
            var uv2:=PackedVector2Array()
            pts.resize(count)
            normals.resize(count)
            tangents.resize(count*4)
            uv.resize(count)
            if page>=0:uv2.resize(count)
            for j in count:
                var k:=j*14
                pts[j]=Vector3(f[k],f[k+1],f[k+2])
                normals[j]=Vector3(f[k+3],f[k+4],f[k+5])
                for a in 4:tangents[j*4+a]=f[k+6+a]
                uv[j]=Vector2(f[k+10],f[k+11])
                if page>=0:uv2[j]=Vector2(f[k+12],f[k+13])
            var arrays: Array=[]
            arrays.resize(Mesh.ARRAY_MAX)
            arrays[Mesh.ARRAY_VERTEX]=pts
            arrays[Mesh.ARRAY_NORMAL]=normals
            arrays[Mesh.ARRAY_TANGENT]=tangents
            arrays[Mesh.ARRAY_TEX_UV]=uv
            if page>=0:arrays[Mesh.ARRAY_TEX_UV2]=uv2
            arrays[Mesh.ARRAY_INDEX]=indices
            mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
            var idx:=mesh.get_surface_count()-1
            mesh.surface_set_name(idx,key)
            mesh.surface_set_material(idx,palette.fetch(key))
        persist(mesh,SOLIDS+title.to_snake_case()+".res")
        var piece:=MeshInstance3D.new()
        piece.mesh=mesh
        piece.gi_mode=GeometryInstance3D.GI_MODE_STATIC if page>=0 else GeometryInstance3D.GI_MODE_DISABLED
        attach(piece,area(part[0]),"Structure" if page>=0 else "Finish")
        if page>=0:
            light_data.add_user(lightmap.get_path_to(piece),Rect2(0,0,1,1),page,-1)

func _baked_daylight() -> void:
    # The dummy rendering backend cannot read Texture2DArray back from a GPU.
    # Serialize the source Images first and refer to them by path, on all platforms.
    var refs := PackedStringArray()
    var path := "res://resources/environments/daylight.tres"
    var desc := FileAccess.open(path,FileAccess.WRITE)
    desc.store_line('[gd_resource type="Texture2DArray" format=3]\n')
    for layer in int(data.daylight.sheets):
        var im:=Image.load_from_file(CACHE+"sky_%d.exr"%layer)
        assert(im != null and not im.is_empty())
        im.convert(Image.FORMAT_RGBAH)
        var imgpath:="res://resources/environments/radiance_%d.res"%layer
        persist(im,imgpath)
        desc.store_line('[ext_resource type="Image" path="%s" id="%s"]'%[imgpath,layer+1])
        refs.append('ExtResource("%s")'%(layer+1))
    desc.store_line('\n[resource]\n_images = Array[Image](['+', '.join(refs)+'])')
    desc.close()
    var tex:=load(path) as Texture2DArray
    assert(tex!=null and tex.get_width()==int(data.daylight.size))
    light_data.lightmap_textures=[tex] as Array[TextureLayered]
    light_data.uses_spherical_harmonics=false
    persist(light_data,"res://resources/environments/transport.res")
    lightmap.directional=false
    lightmap.bounces=int(data.daylight.passes)-1
    lightmap.generate_probes_subdiv=LightmapGI.GENERATE_PROBES_DISABLED
    lightmap.light_data=light_data

func collision(body: CollisionObject3D,label:String,pos:Vector3,size:Vector3,rot:=Basis.IDENTITY) -> void:
    var shape:=CollisionShape3D.new()
    if not shapes.has(size):
        var hull:=BoxShape3D.new()
        hull.size=size
        shapes[size]=hull
    shape.shape=shapes[size]
    shape.transform=Transform3D(rot,pos)
    attach(shape,body,label)

func _physics() -> void:
    var groups: Dictionary={}
    for record: Array in data.colliders:
        var label:String=record[0]+"_"+record[1]
        if not groups.has(label):
            var body:=StaticBody3D.new()
            body.set_meta(&"surface",record[1])
            body.collision_layer=1
            body.collision_mask=2
            groups[label]=attach(body,area(record[0]),record[1].capitalize()+" hull")
        var group:StaticBody3D=groups[label]
        collision(group,"Section_%03d"%(group.get_child_count()+1),v(record[2]),v(record[3]),axes(record[4]))
        if record.size() > 5 and record[5]:
            group.get_child(-1).set_meta(&"daylight_pane", true)
    for record:Array in data.occluders:
        var node:=OccluderInstance3D.new()
        var box:=BoxOccluder3D.new()
        box.size=v(record[2])
        node.occluder=box
        node.transform=Transform3D(axes(record[3]),v(record[1]))
        attach(node,area(record[0]),"SolidOccluder")

func _read_models() -> void:
    for group: String in ["architecture","vegetation","industrial","furniture"]:
        var scene:Node=load("res://assets/models/%s/%s.glb"%[group,group]).instantiate()
        for part:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
            var mesh:=part.mesh.duplicate() as ArrayMesh
            for ix in mesh.get_surface_count():
                var material:=mesh.surface_get_material(ix)
                mesh.surface_set_material(ix,palette.fetch(material.resource_name))
            persist(mesh,SOLIDS+"prop_"+String(part.name).to_snake_case()+".res")
            prototypes[String(part.name)]=[[mesh,Transform3D.IDENTITY]]
        scene.free()
    for key:String in data.library:
        if not data.library[key] is String:continue
        var scene:Node=load(data.library[key]).instantiate()
        var items: Array=[]
        for part:MeshInstance3D in scene.find_children("*","MeshInstance3D",true,false):
            var transform:=part.transform
            var anc:=part.get_parent()
            while anc != scene and anc is Node3D:
                transform=anc.transform*transform
                anc=anc.get_parent()
            if key in ["shrub_02","weed_plant_02"]:
                transform.origin.x=0
                transform.origin.z=0
            var model:=part.mesh as ArrayMesh
            if not model.resource_path.begins_with(SOLIDS):
                var clone:=model.duplicate() as ArrayMesh
                persist(clone,SOLIDS+"scan_"+key.to_snake_case()+"_%02d.res"%items.size())
                model=clone
            items.append([model,transform])
        assert(items.size()>0,key)
        prototypes[key]=items
        scene.free()

func part_model(key:String) -> MeshInstance3D:
    var node:=MeshInstance3D.new()
    node.mesh=prototypes[key][0][0]
    return node

func _set_dressing() -> void:
    for prop:Array in data.props:
        var key:String=prop[1]
        var p:=v(prop[2])
        var transform:=Transform3D(Basis(Vector3.UP,deg_to_rad(prop[3])).scaled_local(v(prop[4])),p)
        var variant:=int(prop[6])
        var items:Array=prototypes[key]
        assert(variant<items.size(),key)
        for i in items.size():
            if variant>=0 and i!=variant:continue
            var tag:="%s_%s_%d_%d_%d"%[prop[0],key,i,floori(p.x/18),floori(p.z/18)]
            if not batches.has(tag):batches[tag]=[prop[0],key,items[i][0],prop[5],[]]
            batches[tag][4].append(transform*items[i][1])
    for tag:String in batches:
        var batch:Array=batches[tag]
        var placements:Array=batch[4]
        var node:GeometryInstance3D
        if placements.size()<=1:
            var single:=MeshInstance3D.new()
            single.mesh=batch[2]
            single.transform=placements.front()
            node=single
        else:
            var grouped:=MultiMeshInstance3D.new()
            var multi:=MultiMesh.new()
            multi.transform_format=MultiMesh.TRANSFORM_3D
            multi.mesh=batch[2]
            multi.instance_count=placements.size()
            for i in placements.size():multi.set_instance_transform(i,placements[i])
            grouped.multimesh=multi
            node=grouped
        node.gi_mode=GeometryInstance3D.GI_MODE_DISABLED
        if batch[1] in ["GrassTuft","Alder0","Alder1","weed_plant_02","Drain"]:
            node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        if float(batch[3])>0:
            node.visibility_range_end=batch[3]
            node.visibility_range_end_margin=minf(3.,float(batch[3])*.074)
        node.set_meta("catalog",batch[1])
        attach(node,area(batch[0]),batch[1])

func _interaction() -> void:
    for row:Array in data.doors:
        var leaf:=DOOR.new()
        leaf.title=row[1]
        leaf.width=row[5]
        leaf.height=row[6]
        leaf.initial_angle=row[8]
        leaf.position=v(row[3])+Vector3.UP*.007
        leaf.rotation.y=deg_to_rad(row[4]+(180. if row[7]<0. else 0.))
        leaf.collision_layer=1
        leaf.collision_mask=2
        attach(leaf,area(row[0]),"Door_"+row[1])
        var body:=part_model("Door"+row[2].capitalize())
        body.position.x=leaf.width*.5
        body.scale=Vector3(leaf.width,leaf.height/2.202,1)
        attach(body,leaf,"Leaf")
        collision(leaf,"SweptPanel",Vector3(leaf.width*.5,leaf.height*.5,0),Vector3(leaf.width,.999*leaf.height,.078))
    for row:Array in data.interact:
        var control:=PANEL.new()
        control.title=row[5]
        control.kind=row[1]
        control.circuit=row[2]
        control.description=row[6]
        control.collision_layer=4
        control.collision_mask=0
        control.position=v(row[3])
        control.rotation.y=deg_to_rad(row[4])
        attach(control,area(row[0]),row[1].capitalize()+"_"+row[2])
        if control.kind!="inspect":
            attach(part_model("Breaker" if control.kind=="power" else "Switch"),control,"Faceplate")
        var scale:=Vector3(.27,.29,.16)
        if control.kind=="power":scale=Vector3(.52,.65,.46)
        if control.kind=="inspect":scale=Vector3(.78,.51,.16)
        collision(control,"Sensor",Vector3(0,0,.033),scale)

func _locators() -> void:
    for row:Array in data.markers:
        var marker:=Marker3D.new()
        marker.position=v(row[1])
        marker.set_meta("zone",row[0])
        attach(marker,area("Waypoints"),row[0])
    for row:Array in data.ambience:
        var source:=Marker3D.new()
        source.position=v(row[2])
        source.set_meta("cue",row[1])
        source.set_meta("radius",row[3])
        source.set_meta("gain",row[4])
        attach(source,area("SoundSources"),row[1].capitalize())
