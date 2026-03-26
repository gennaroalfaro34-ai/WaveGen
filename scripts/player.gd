extends CharacterBody2D

# --- AJUSTES ---
@export var velocidad_x: float = 450.0
@export var velocidad_y: float = 450.0
@export var skin_actual: DatosWave

# --- PROGRESO ---
var posicion_inicio: float = 0.0
var posicion_meta_x: float = 0.0
@onready var barra_progreso = get_parent().get_node_or_null("CanvasLayer/BarraProgreso")
@onready var interfaz_victoria = get_parent().get_node_or_null("InterfazVictoria")

# --- ESTADOS ---
var victoria: bool = false
var esta_muerto: bool = false
var altura_y_camara: float = 0.0

# --- NODOS ---
@onready var sprite = $Sprite2D
@onready var estela = $Line2D
@onready var camara = $Camera2D
@onready var zona_muerte = $zonamuerte 
@onready var p_muerte = $ParticulasMuerte
@onready var p_victoria = $ParticulasVictoria

func _ready():
	posicion_inicio = global_position.x
	
	# Buscar la meta más lejana para calcular el 100% de la barra
	var metas = get_tree().get_nodes_in_group("meta")
	for m in metas:
		if m.global_position.x > posicion_meta_x:
			posicion_meta_x = m.global_position.x
	
	# Configuración de nodos visuales
	if estela: estela.top_level = true
	if camara:
		camara.top_level = true 
		altura_y_camara = global_position.y
	
	actualizar_apariencia()

func _physics_process(delta):
	# Si está muerto, no hace nada
	if esta_muerto: return 

	# Si ganó, hace la pirueta de GD
	if victoria:
		velocity.x = velocidad_x * 0.4
		velocity.y = lerp(velocity.y, 0.0, 0.1)
		rotation_degrees += 720 * delta 
		move_and_slide()
		return

	# --- MOVIMIENTO NORMAL ---
	velocity.x = velocidad_x
	var subiendo = Input.is_action_pressed("ui_accept") or \
				   Input.is_action_pressed("ui_up") or \
				   Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	
	velocity.y = -velocidad_y if subiendo else velocidad_y
	move_and_slide()
	
	# --- ACTUALIZAR BARRA ---
	actualizar_barra()
	
	# --- DETECCIÓN DE COLISIONES ---
	if zona_muerte:
		# Revisar áreas (Meta)
		for area in zona_muerte.get_overlapping_areas():
			if area.is_in_group("meta"):
				celebrar_victoria()
		
		# Revisar cuerpos (Pinchos o bloques Meta)
		for cuerpo in zona_muerte.get_overlapping_bodies():
			if cuerpo.is_in_group("meta"):
				celebrar_victoria()
			elif cuerpo is TileMapLayer or ("collision_layer" in cuerpo and cuerpo.collision_layer & 2):
				morir()

	# --- ROTACIÓN VISUAL ---
	if is_on_floor() or is_on_ceiling():
		rotation_degrees = 0
	else:
		rotation_degrees = -45 if subiendo else 45
	
	actualizar_camara()
	if estela: gestionar_estela()

func actualizar_barra():
	if barra_progreso and posicion_meta_x > posicion_inicio:
		var total = posicion_meta_x - posicion_inicio
		var actual = global_position.x - posicion_inicio
		var porcentaje = (actual / total) * 100
		# La barra se queda en 99 hasta que toque la meta físicamente
		barra_progreso.value = clamp(porcentaje, 0, 99)

func morir():
	if esta_muerto or victoria: return
	esta_muerto = true
	
	sprite.visible = false
	if estela: estela.visible = false
	if p_muerte:
		p_muerte.restart()
		p_muerte.emitting = true
	
	# Espera 1 segundo para ver la explosión
	await get_tree().create_timer(1.0).timeout
	get_tree().call_deferred("reload_current_scene")

func celebrar_victoria():
	if victoria or esta_muerto: return
	victoria = true
	
	if barra_progreso: barra_progreso.value = 100
	if p_victoria:
		p_victoria.restart()
		p_victoria.emitting = true
	
	# Desvanecer al player mientras gira
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.2)
	
	# Esperar a que termine la animación y mostrar la ESCENA REUTILIZABLE
	await get_tree().create_timer(1.5).timeout
	if interfaz_victoria:
		interfaz_victoria.aparecer()
	else:
		get_tree().call_deferred("reload_current_scene")

func actualizar_camara():
	if camara:
		camara.global_position.x = global_position.x + 300
		camara.global_position.y = altura_y_camara

func actualizar_apariencia():
	if not is_node_ready() or skin_actual == null: return
	sprite.texture = skin_actual.textura_sprite
	sprite.scale = skin_actual.escala_sprite

func gestionar_estela():
	estela.add_point(global_position)
	if estela.get_point_count() > 100:
		estela.remove_point(0)
