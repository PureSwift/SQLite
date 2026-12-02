sqliteswift_add_c_module(CSQLite sqlite3)

sqliteswift_add_library(SQLite)
target_link_libraries(SQLite PUBLIC
  CSQLite)
