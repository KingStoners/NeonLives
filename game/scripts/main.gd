
extends Node3D

const PLAYER = preload("res://game/scenes/player.tscn")

var rng = RandomNumberGenerator.new()

func _ready():
    rng.seed = 27012026
    create_environment()
    create_city()
    create_player()

func create_environment():
    var world = WorldEnvironment.new()
    var env = Environment.new()

    env.background_mode = Environment.BG_SKY
    env.sky = Sky.new()
    env.sky.sky_material = ProceduralSkyMaterial.new()
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.65, 0.72, 0.85)
    env.ambient_light_energy = 0.8

    world.environment = env
    add_child(world)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -35, 0)
    sun.light_energy = 1.2
    sun.shadow_enabled = true
    add_child(sun)

func create_city():
    create_box(
        "CityGround",
        Vector3(300, 1, 300),
        Vector3(0, -0.5, 0),
        Color(0.19, 0.23, 0.20),
        true
    )

    # Main road network
    create_box(
        "MainRoadNorthSouth",
        Vector3(12, 0.12, 300),
        Vector3(0, 0.08, 0),
        Color(0.075, 0.08, 0.09),
        false
    )

    create_box(
        "MainRoadEastWest",
        Vector3(300, 0.12, 12),
        Vector3(0, 0.08, 0),
        Color(0.075, 0.08, 0.09),
        false
    )

    # City blocks
    for x in range(-5, 6):
        for z in range(-5, 6):
            if abs(x) < 1 or abs(z) < 1:
                continue

            create_building(
                Vector3(x * 24.0, 0, z * 24.0)
            )

func create_building(pos: Vector3):
    var width = rng.randf_range(11.0, 17.0)
    var depth = rng.randf_range(11.0, 17.0)
    var height = rng.randf_range(9.0, 32.0)

    var palette = [
        Color(0.48, 0.49, 0.50),
        Color(0.65, 0.59, 0.48),
        Color(0.35, 0.43, 0.48),
        Color(0.72, 0.69, 0.60),
        Color(0.30, 0.34, 0.38)
    ]

    var material_color = palette[
        rng.randi_range(0, palette.size() - 1)
    ]

    create_box(
        "Building",
        Vector3(width, height, depth),
        pos + Vector3(0, height / 2.0, 0),
        material_color,
        true
    )

func create_box(
    object_name: String,
    dimensions: Vector3,
    pos: Vector3,
    color: Color,
    collision_enabled: bool
):
    var body = StaticBody3D.new() if collision_enabled else Node3D.new()
    body.name = object_name
    body.position = pos

    var mesh_instance = MeshInstance3D.new()
    var mesh = BoxMesh.new()
    mesh.size = dimensions

    var material = StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.85

    mesh.material = material
    mesh_instance.mesh = mesh
    body.add_child(mesh_instance)

    if collision_enabled:
        var shape = CollisionShape3D.new()
        var box = BoxShape3D.new()
        box.size = dimensions
        shape.shape = box
        body.add_child(shape)

    add_child(body)

func create_player():
    var player = PLAYER.instantiate()
    player.position = Vector3(0, 1.2, 12)
    add_child(player)
