cmake_minimum_required(VERSION 3.10)
project(System4_FixedPoint C)

set(CMAKE_C_STANDARD 99)
set(CMAKE_C_STANDARD_REQUIRED ON)
set(CMAKE_C_EXTENSIONS OFF)
if(NOT CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()
add_compile_options(-Wall -Wextra -Wpedantic)

include_directories(include include/core include/model include/analysis include/team third_party/icd)

file(GLOB S4_SRC src/core/*.c src/model/*.c src/analysis/*.c src/team/*.c)
add_library(s4core STATIC ${S4_SRC})
target_link_libraries(s4core m)

add_executable(run_analysis tools/run_analysis.c)
target_link_libraries(run_analysis s4core)

add_executable(system4_proof tests/proof/system4_proof.c)
target_link_libraries(system4_proof s4core)

# Kode tim (third_party/team): Role 3 dan Role 1/2/5 memakai header dengan guard yang sama
# (EKF_TYPES_H), jadi masing-masing dikompilasi sebagai library terpisah.
add_library(team_s3 STATIC third_party/team/s3/ekf_algebra_v2.c third_party/team/s3/ekf_algebra_v2_adapter.c)
target_include_directories(team_s3 PRIVATE third_party/team/s3)
target_compile_options(team_s3 PRIVATE -w)
add_library(team_s5 STATIC third_party/team/s5/ekf_predict.c third_party/team/s5/meas_update.c
            third_party/team/s5/ekf_algebra_bridge.c)
target_include_directories(team_s5 PUBLIC third_party/team/s5)
target_compile_options(team_s5 PRIVATE -w)
target_link_libraries(team_s5 team_s3 s4core m)

add_executable(s4_team_audit tools/s4_team_audit.c)
target_link_libraries(s4_team_audit team_s5 s4core)

enable_testing()
foreach(t test_fixed_math test_divider test_cordic test_adapter test_quant_stress test_models test_team_compat test_apfx)
  add_executable(${t} tests/unit/${t}.c)
  target_include_directories(${t} PRIVATE tests/unit)
  target_link_libraries(${t} s4core)
  add_test(NAME ${t} COMMAND ${t})
endforeach()
add_executable(test_s3emu tests/unit/test_s3emu.c)
target_include_directories(test_s3emu PRIVATE tests/unit)
target_link_libraries(test_s3emu team_s5 s4core)
add_test(NAME test_s3emu COMMAND test_s3emu)
add_test(NAME system4_proof COMMAND system4_proof ${CMAKE_SOURCE_DIR}/results)
