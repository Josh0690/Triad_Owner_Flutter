cmake_minimum_required(VERSION 3.13)
project(runner LANGUAGES CXX)

set(BINARY_NAME "triad_coffee_flutter")
set(CMAKE_INSTALL_RPATH "$ORIGIN/lib")

cmake_policy(SET CMP0063 NEW)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(BUILD_BUNDLE_DIR "${PROJECT_BINARY_DIR}/bundle")
set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}/lib")

find_package(PkgConfig REQUIRED)
pkg_check_modules(GTK REQUIRED IMPORTED_TARGET gtk+-3.0)

add_subdirectory(${FLUTTER_MANAGED_DIR} managed_flutter)
add_subdirectory(runner)

target_link_libraries(${BINARY_NAME} PRIVATE flutter)
target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::GTK)

set(FLUTTER_TOOL_ENVIRONMENT
  "FLUTTER_STORAGE_BASE_URL=${FLUTTER_STORAGE_BASE_URL}"
)
