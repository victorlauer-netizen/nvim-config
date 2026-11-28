" Vizzy: highlight baseado no syntax do Python, com os nomes da linguagem
if exists("b:current_syntax")
  finish
endif

runtime! syntax/python.vim
unlet! b:current_syntax

" eventos (blocos de início)
syn keyword vizzyEvent on_start on_part_exploded on_part_collide
syn keyword vizzyEvent on_enter_soi on_crafts_docked on_receive

" decoradores de definição
syn match vizzyDecorator "@\(receive\|custom_instruction\|custom_expression\)\>"

" instruções (statements)
syn keyword vizzyStmt wait_seconds wait_until display local_log flight_log
syn keyword vizzyStmt comment user_input activate_stage switch_craft speak
syn keyword vizzyStmt broadcast broadcast_to_craft broadcast_to_nearby_crafts
syn keyword vizzyStmt set_target set_activation_group set_craft_heading
syn keyword vizzyStmt set_craft_pitch set_craft_pitch_pids set_craft_roll_pids
syn keyword vizzyStmt set_roll set_pitch set_yaw set_throttle set_brake
syn keyword vizzyStmt set_slider_1 set_slider_2 set_slider_3 set_slider_4
syn keyword vizzyStmt set_translate_forward set_translate_right set_translate_up
syn keyword vizzyStmt set_translation_mode
syn match vizzyStmt "\<set_time_mode_\w*\>"
syn match vizzyStmt "\<set_camera_\w*\>"
syn match vizzyStmt "\<set_part_\w*\>"
syn match vizzyStmt "\<lock_heading_\w*\>"
syn match vizzyStmt "\<beep_\w*\>"

" expressões (valores retornados), por família de nomes
syn match vizzyExpr "\<\(altitude\|orbit\|atmosphere\|performance\|fuel\|nav\|velocity\|input\|misc\|time\|name\)_\w*\>"
syn match vizzyExpr "\<\(part\|craft\|planet\|convert_to\|get_terrain\)_\w*\>"
syn match vizzyExpr "\<\(activation_group\|cast_ray\|note_frequency\|evaluate_expression\)\>"
syn match vizzyExpr "\<vec\.\w\+\>"
syn match vizzyExpr "\<string\.\w\+\>"
syn match vizzyExpr "\<vec\>"

" funções nativas usadas pela Vizzy
syn keyword vizzyBuiltin abs floor ceil round sqrt sin cos tan asin acos atan
syn keyword vizzyBuiltin log log10 radians degrees atan2 random min max len

hi def link vizzyEvent     Special
hi def link vizzyDecorator PreProc
hi def link vizzyStmt      Macro
hi def link vizzyExpr      Type
hi def link vizzyBuiltin   Function

let b:current_syntax = "vizzy"
