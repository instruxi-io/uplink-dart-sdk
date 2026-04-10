cmake_minimum_required(VERSION 3.14)

project(storj_uplink_library VERSION 0.1.0 LANGUAGES C)

# Look for the pre-built uplink.dll in a known location.
# Users should place the built library in this directory.

find_library(UPLINK_LIBRARY
  NAMES uplink
  PATHS
    ${CMAKE_CURRENT_SOURCE_DIR}/lib
)

if(NOT UPLINK_LIBRARY)
  message(WARNING "uplink.dll not found. Please build it from https://github.com/storj/uplink-c and place it in ${CMAKE_CURRENT_SOURCE_DIR}/lib/")
endif()

# Bundle the DLL with the Flutter app.
if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/lib/uplink.dll")
  install(FILES "${CMAKE_CURRENT_SOURCE_DIR}/lib/uplink.dll"
    DESTINATION "${CMAKE_INSTALL_PREFIX}/bin"
    COMPONENT Runtime
  )
endif()

# Create a dummy target for the Flutter build system.
add_library(storj_uplink SHARED "storj_uplink_plugin.c")

set_target_properties(storj_uplink PROPERTIES
  OUTPUT_NAME "storj_uplink"
)
