// Mistria Scene Fix
//
// Some scenes end while you're still walking off. When the walk ends just after the scene does, the game puts
// you back in its "in a scene" state with no scene left to end it, and you can't move or open the menu.
// This mod notices that and does what the game does at the end of every scene: it gives you control back.

#macro SCENEFIX_VERSION "0.1.0"
#macro SCENEFIX_NAME "scenefix"
// Frames you have to be stuck in a row. The game itself passes through this state for a frame or two.
#macro SCENEFIX_WAIT 20

function scenefix_rt() {
    if (global[$ "__scenefix"] == undefined) { global.__scenefix = { registered: false, stuck: 0, freed: 0 }; }
    return global.__scenefix;
}
function scenefix_register_callbacks() {
    var _rt = scenefix_rt();
    if (_rt.registered) { return; }
    _rt.registered = true;
    mmapi_register(scenefix_tick);
}

// In the scene state, while there's no scene, trip, window or bedtime that it could belong to.
function scenefix_stuck() {
    if (!instance_exists(Game) || !instance_exists(obj_ari) || ARI == undefined || !is_world_room(room())) { return false; }
    if (obj_ari.fsm.current_state_id() != PlayerState.Cutscene || obj_ari.fsm.next_state != undefined) { return false; }
    if (MIST.is_running() || !MIST.queued_scenes.is_empty() || game_paused() || TAXI.is_traveling()) { return false; }
    return ARI.end_of_day_status == undefined && ARI.end_of_day_sequence != true && ANCHOR.get_menu(Menu.Eod) == undefined;
}
function scenefix_tick() {
    var _rt = scenefix_rt();
    if (!scenefix_stuck()) { _rt.stuck = 0; return; }
    _rt.stuck++;
    if (_rt.stuck < SCENEFIX_WAIT) { return; }
    _rt.stuck = 0;
    _rt.freed++;
    obj_ari.fsm.change_state(PlayerState.Default);
    mmapi_log_info(SCENEFIX_NAME, "A scene was over but you were still locked. Gave control back.");
}

mmapi_mod_declare(SCENEFIX_NAME, SCENEFIX_VERSION);
scenefix_register_callbacks();
