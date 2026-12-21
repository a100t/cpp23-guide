cmake_minimum_required(VERSION 3.20)
project(timebox LANGUAGES CXX)

add_library(report parse.cpp summarize.cpp write.cpp)
target_compile_features(report PUBLIC cxx_std_23)

add_executable(timebox main.cpp)
target_link_libraries(timebox PRIVATE report)

enable_testing()
add_executable(check_report tests.cpp)
target_link_libraries(check_report PRIVATE report)
add_test(NAME report COMMAND check_report)

add_executable(requests requests.cpp)
target_link_libraries(requests PRIVATE report)
