cmake_minimum_required(VERSION 3.10)

project(storj_uplink_library VERSION 0.1.0 LANGUAGES C)

# Minimal shared library target for the Flutter plugin system.
add_library(storj_uplink SHARED "storj_uplink_plugin.c")

set_target_properties(storj_uplink PROPERTIES
  OUTPUT_NAME "storj_uplink"
  CXX_VISIBILITY_PRESET hidden
)

# Bundle libuplink.so with the app if available.
set(UPLINK_SO "${CMAKE_CURRENT_SOURCE_DIR}/lib/libuplink.so")
if(EXISTS "${UPLINK_SO}")
  set(storj_uplink_bundled_libraries "${UPLINK_SO}" PARENT_SCOPE)
else()
  message(WARNING "libuplink.so not found in ${CMAKE_CURRENT_SOURCE_DIR}/lib/")
endif()
