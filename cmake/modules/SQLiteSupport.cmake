# Where SQLite installs, and how its modules are added.

# The Swift resource directory's name for the system: `linux`.
if(NOT SWIFT_SYSTEM_NAME)
  string(TOLOWER "${CMAKE_SYSTEM_NAME}" SWIFT_SYSTEM_NAME)
endif()

# The directory of the resource directory that holds modules for the
# target's architecture. When cross compiling, set this (or
# CMAKE_SYSTEM_PROCESSOR) to the target's.
if(NOT SWIFT_SYSTEM_ARCH)
  set(SWIFT_SYSTEM_ARCH "${CMAKE_SYSTEM_PROCESSOR}")
endif()

set(SQLITESWIFT_INSTALL_LIBDIR "lib/swift/${SWIFT_SYSTEM_NAME}" CACHE STRING
  "Where libraries install, under the prefix")
set(SQLITESWIFT_INSTALL_SWIFTMODULEDIR "${SQLITESWIFT_INSTALL_LIBDIR}/${SWIFT_SYSTEM_ARCH}" CACHE STRING
  "Where Swift modules install, under the prefix")
set(SQLITESWIFT_INSTALL_CMODULEDIR "lib/swift" CACHE STRING
  "Where C modules install, each in a directory of its name, under the prefix")

# Adds one of SQLite's Swift libraries, named for its module, from the
# Swift sources in Sources/<name>.
#
#   sqliteswift_add_library(<name>)
function(sqliteswift_add_library name)
  file(GLOB_RECURSE sources CONFIGURE_DEPENDS
    ${PROJECT_SOURCE_DIR}/Sources/${name}/*.swift)
  add_library(${name} ${sources})

  set_target_properties(${name} PROPERTIES
    INTERFACE_INCLUDE_DIRECTORIES ${CMAKE_Swift_MODULE_DIRECTORY})

  install(TARGETS ${name}
    ARCHIVE DESTINATION ${SQLITESWIFT_INSTALL_LIBDIR}
    LIBRARY DESTINATION ${SQLITESWIFT_INSTALL_LIBDIR}
    RUNTIME DESTINATION bin)
  install(FILES
      ${CMAKE_Swift_MODULE_DIRECTORY}/${name}.swiftmodule
      ${CMAKE_Swift_MODULE_DIRECTORY}/${name}.swiftdoc
    DESTINATION ${SQLITESWIFT_INSTALL_SWIFTMODULEDIR}
    OPTIONAL)
endfunction()

# Adds a C module over a system library: the module map and its header, in
# Sources/<name>, installed in the resource directory where Clang finds the
# module, as the Swift modules over it are built without library evolution and
# whoever imports them imports it as well. <pkg-config module> gives the
# library's headers and flags.
#
#   sqliteswift_add_c_module(<name> <pkg-config module>)
function(sqliteswift_add_c_module name module)
  pkg_check_modules(${name}_PC REQUIRED IMPORTED_TARGET ${module})
  add_library(${name} INTERFACE)
  target_include_directories(${name} INTERFACE
    ${PROJECT_SOURCE_DIR}/Sources/${name})
  target_link_libraries(${name} INTERFACE PkgConfig::${name}_PC)
  install(FILES
      ${PROJECT_SOURCE_DIR}/Sources/${name}/module.modulemap
      ${PROJECT_SOURCE_DIR}/Sources/${name}/shim.h
    DESTINATION ${SQLITESWIFT_INSTALL_CMODULEDIR}/${name})
endfunction()
