cmake_minimum_required(VERSION 3.20)
project(burnout_revenge C CXX)
set(CMAKE_C_STANDARD 11)
if(NOT ANDROID)                                    # android/build-apk.sh names its own SDL2, glslang and Vulkan
    list(PREPEND CMAKE_MODULE_PATH ${CMAKE_SOURCE_DIR}/cmake)
    list(PREPEND CMAKE_PREFIX_PATH ${CMAKE_SOURCE_DIR}/deps)
    set(Vulkan_INCLUDE_DIR ${CMAKE_SOURCE_DIR}/deps/include CACHE PATH "")
    find_library(VK_SO NAMES vulkan libvulkan.so.1 REQUIRED)
    set(Vulkan_LIBRARY ${VK_SO} CACHE FILEPATH "")   # found, not linked: the toolkit opens it at run time
endif()
set(XBOXRECOMP_NO_GL ON CACHE BOOL "" FORCE)
set(XBOXRECOMP_ENHANCE ON CACHE BOOL "" FORCE)      # render scale, filter
set(XBOXRECOMP_OVERLAY ON CACHE BOOL "" FORCE)      # the F1 menu
add_compile_options(-ffp-contract=off)           # x86 results: no fused multiply-add
foreach(t SPIRV-Tools-opt SPIRV-Tools)             # deps/ has glslang without its optimizer
    add_library(${t} INTERFACE)
endforeach()
add_subdirectory(xboxrecomp)

file(GLOB GEN CONFIGURE_DEPENDS src/recomp/gen/*.c)
if(ANDROID)                                        # SDL's activity loads libmain.so and calls SDL_main
    add_library(burnout_revenge SHARED src/main.c src/recomp_manual.c ${GEN})
    set_target_properties(burnout_revenge PROPERTIES OUTPUT_NAME main)
    target_link_options(burnout_revenge PRIVATE -Wl,-Bsymbolic -Wl,--no-undefined -Wl,--as-needed)
    set(SDL_INC ${BR_SDL2}/include ${BR_SDL2}/include/SDL2)
else()
    add_executable(burnout_revenge src/main.c src/recomp_manual.c ${GEN})
    target_link_options(burnout_revenge PRIVATE -rdynamic)
    set(SDL_INC deps/include deps/include/SDL2)
endif()
# The game's code sees none of the toolkit's options (LINK_ONLY), so changing one does not rebuild it (20 min).
set(X xboxrecomp/src)
target_include_directories(burnout_revenge PRIVATE src src/recomp/gen xboxrecomp/include ${X} ${X}/kernel ${X}/platform ${X}/video
    ${X}/video/.. ${X}/input ${X}/d3d ${X}/apu ${X}/audio ${X}/usb ${X}/nv2a ${X}/install ${X}/soundtrack)
target_include_directories(burnout_revenge SYSTEM PRIVATE ${SDL_INC})
target_compile_definitions(burnout_revenge PRIVATE XBOXRECOMP_HAVE_VULKAN=1 _GNU_SOURCE)
target_compile_options(burnout_revenge PRIVATE -include ${CMAKE_SOURCE_DIR}/${X}/platform/xr_log.h)
set_source_files_properties(src/main.c src/recomp_manual.c PROPERTIES INCLUDE_DIRECTORIES "${CMAKE_SOURCE_DIR}/${X}/overlay;${CMAKE_SOURCE_DIR}/${X}/enhance"
    COMPILE_DEFINITIONS "RECOMP_ENV_HAVE_ENHANCE_KEYS;XBOXRECOMP_HAVE_OVERLAY=1")
set_source_files_properties(${GEN} PROPERTIES COMPILE_OPTIONS "-O2;-w;-fno-strict-aliasing;-fwrapv")
add_library(toolkit INTERFACE)
target_link_libraries(toolkit INTERFACE $<LINK_ONLY:xboxrecomp>)
target_link_libraries(burnout_revenge PRIVATE toolkit)
