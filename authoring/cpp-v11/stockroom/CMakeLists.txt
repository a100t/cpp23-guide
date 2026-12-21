cmake_minimum_required(VERSION 3.20)
project(stockroom LANGUAGES CXX)
add_executable(stockroom
    main.cpp stock.cpp)
target_compile_features(stockroom
    PRIVATE cxx_std_23)
