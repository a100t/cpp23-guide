cmake_minimum_required(VERSION 3.20)
project(scale_demo LANGUAGES CXX)

add_library(mathlib scale.cpp)
target_compile_features(mathlib
    PUBLIC cxx_std_23)
add_executable(demo main.cpp)
target_link_libraries(demo
    PRIVATE mathlib)
