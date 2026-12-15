cmake_minimum_required(VERSION 3.24)
project(lua_ui LANGUAGES C CXX)
include(FetchContent)
FetchContent_Declare(yoga
    URL https://codeload.github.com/facebook/yoga/tar.gz/refs/tags/v3.2.1
    URL_HASH SHA256=86b399ac31fd820d8ffa823c3fae31bb690b6fc45301b2a8a966c09b5a088b55
    SOURCE_SUBDIR yoga)
FetchContent_MakeAvailable(yoga)
if(NOT TARGET sdk_lua54)
    add_subdirectory(../../sdk/lua sdk_lua)
endif()
add_library(lua_ui STATIC overlay.c console.c)
target_include_directories(lua_ui PRIVATE ../ui ../../sdk)
target_link_libraries(lua_ui PRIVATE sdk_lua54 yogacore)
enable_testing()
if(PROJECT_IS_TOP_LEVEL OR TARGET eidos)
    add_executable(test_lua_overlay test_overlay.c ../../sdk/lua/runtime.c ../../sdk/lua/bindings.c ../../sdk/json_read.c)
    target_include_directories(test_lua_overlay PRIVATE ../ui ../../sdk)
    target_link_libraries(test_lua_overlay PRIVATE lua_ui sdk_lua54)
    # Generate isolated test inputs in the build tree. No installed mod is required.
    set(fixture "${CMAKE_CURRENT_BINARY_DIR}/layout_fixture")
    file(MAKE_DIRECTORY "${fixture}")
    file(WRITE "${fixture}/layout.lua" [=[
        assert(not Game and not SDK and not CreateFrame and not UIParent)
        assert(Mod.Game and Mod.UI.Parent)
        local p = Mod.UI.CreateFrame("Panel", nil, Mod.UI.Parent)
        p:SetStyle({width=168, height=48, padding=8, gap=6, flexDirection="row", alignItems="center"})
        local icon = Mod.UI.CreateFrame("Texture", nil, p)
        icon:SetStyle({width=32, height=32})
        icon:SetTexture("game://ui/icons/bag")
        local text = Mod.UI.CreateFrame("Text", nil, p)
        text:SetStyle({flexGrow=1, height=16})
        text:SetText(Mod.GetString("title"))
    ]=])
    add_test(NAME lua_overlay COMMAND test_lua_overlay "${fixture}/layout.lua")
endif()

if(TARGET eidos_platform)
    add_executable(lua_ui_preview preview.c overlay.c console.c)
    set_source_files_properties(overlay.c console.c preview.c PROPERTIES COMPILE_DEFINITIONS
        "$<$<STREQUAL:$<TARGET_PROPERTY:NAME>,lua_ui_preview>:ui_text=sample_text;ui_app_icon=sample_icon>")
    target_include_directories(lua_ui_preview PRIVATE ../ui ../avatar ../../sdk ../../tests)
    target_link_libraries(lua_ui_preview PRIVATE eidos eidos_sdl3 sdk_lua54 yogacore)
    file(WRITE "${fixture}/eidos_mod.txt" "name = Layout test\nlua = layout.lua\n")
    file(WRITE "${fixture}/strings.txt" "title = Layout test\n")
    set(second "${CMAKE_CURRENT_BINARY_DIR}/second")
    file(MAKE_DIRECTORY "${second}")
    file(WRITE "${second}/eidos_mod.txt" "name = Other\norder = 50\nstate = second\nui_lua = other.lua\n")
    file(WRITE "${second}/other.lua" [=[
        if Mod.namespace ~= "second" or Mod.name ~= "Other" then return end
        local label = Mod.UI.CreateFrame("Text", nil, Mod.UI.Parent)
        label:SetStyle({height = 16})
        label:SetText(Mod.name)
    ]=])
    add_test(NAME lua_examples COMMAND lua_ui_preview --check
        "${CMAKE_CURRENT_SOURCE_DIR}/../../../mods/session-clock"
        "${CMAKE_CURRENT_SOURCE_DIR}/../../../mods/patrol"
        "${CMAKE_CURRENT_SOURCE_DIR}/../../../mods/npc-v2")
    add_test(NAME lua_mod_coexistence COMMAND lua_ui_preview
        "${fixture}" "${CMAKE_CURRENT_BINARY_DIR}/two.png" "${second}")
    add_test(NAME lua_mod_preview COMMAND lua_ui_preview
        "${fixture}" "${CMAKE_CURRENT_BINARY_DIR}/layout.png")
endif()
