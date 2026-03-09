cmake_minimum_required(VERSION 3.18.1)
project(eter_secure_buffer)

add_library(secure_buffer SHARED ../src/secure_buffer.c)
target_include_directories(secure_buffer PRIVATE ../src)
