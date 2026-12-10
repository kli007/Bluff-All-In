class_name CombatValues
extends Resource
	
@export var no_kb: Vector2 = Vector2(0.0,0.0)
@export var min_kb: Vector2 = Vector2(5.0,0.0)
@export var small_kb: Vector2 = Vector2(150.0, 0.0)
@export var medium_kb: Vector2 = Vector2(300.0, 0.0)
@export var large_kb: Vector2 = Vector2(500.0, 0.0)
@export var exteme_kb: Vector2 = Vector2(3000.0, 0.0)
@export var drag_kb: Vector2 = Vector2(0.0, 500.0)

@export var small_recoil: float = 150.0
@export var medium_recoil: float = 300.0
@export var large_recoil: float = 450.0

@export var player_atk_dmg: float = 15.0
@export var player_proj_dmg: float = 10.0
@export var player_launch_dmg: float = 15.0
@export var player_spike_dmg: float = 15.0

@export var enemy_small_contact_dmg: float = 6.0
@export var enemy_small_attack_dmg: float = 12.0
@export var enemy_medium_attack_dmg: float = 20.0
@export var enemy_large_attack_dmg: float = 35.0

@export var hand_HC_dmg: float = 15.0
@export var hand_pair_dmg: float = 16.0
@export var hand_2pair_dmg: float = 34.0
@export var hand_3kind_dmg: float = 45.0
@export var hand_straight_dmg: float = 82.0
@export var hand_flush_dmg: float = 104.0
@export var hand_FH_dmg: float = 116.0
@export var hand_4kind_dmg: float = 218.0
@export var hand_SF_dmg: float = 590.0
@export var hand_RF_dmg: float = 1273.0

@export var s_rank_mult: float = 1.25
@export var a_rank_mult: float = 1.20
@export var b_rank_mult: float = 1.15
@export var c_rank_mult: float = 1.10
@export var d_rank_mult: float = 1.05
@export var f_rank_mult: float = 1.00

@export var s_rank_thres: float = 1600.0
@export var a_rank_thres: float = 900.0
@export var b_rank_thres: float = 400.0
@export var c_rank_thres: float = 250.0
@export var d_rank_thres: float = 75.0
