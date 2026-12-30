# Embed Lua in the browser module. The VM uses WASI's native struct
# alignment and exception handling for protected calls.
cmake_policy(SET CMP0079 NEW)
set(EIDOS_LUA ON CACHE BOOL "" FORCE)
function(web_lua)
    target_compile_definitions(eidos_platform PRIVATE EIDOS_WEB=1)
    target_sources(eidos_boot PRIVATE web/presenter.c web/save.c)
    target_link_options(eidos_boot PRIVATE
        "-Wl,--wrap=bw_mod_savedata_save_start" "-Wl,--wrap=bw_mod_savedata_save_done"
        "-Wl,--wrap=eidos_platform_presents_ui" "-Wl,--wrap=eidos_ui_frame")
    target_compile_options(sdk_lua54 PRIVATE -mllvm -wasm-enable-sjlj)
    target_compile_definitions(sdk_lua54 PRIVATE BW_WASM_NATIVE_LAYOUT
        _WASI_EMULATED_SIGNAL _WASI_EMULATED_PROCESS_CLOCKS L_tmpnam=64)
    target_link_libraries(sdk_lua54 PUBLIC setjmp wasi-emulated-signal wasi-emulated-process-clocks)
endfunction()
cmake_language(DEFER CALL web_lua)
