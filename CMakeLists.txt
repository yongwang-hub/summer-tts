cmake_minimum_required(VERSION 3.10)

project(summertts LANGUAGES C CXX VERSION 1.0.0)

# 设置 C++ 标准
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 按平台设置输出目录：bin/<os>-<arch>
if (WIN32)
    # Windows: DLL EXE 导入库
    set(TTS_OUTPUT_DIR ${CMAKE_CURRENT_SOURCE_DIR}/bin/windows-amd64)
    message(STATUS "Platform: Windows x64")
elseif(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|ARM64|arm64")
    # Linux ARM64
    set(TTS_OUTPUT_DIR ${CMAKE_CURRENT_SOURCE_DIR}/bin/linux-arm64)
    message(STATUS "Platform: Linux ARM64")
else()
    # Linux x64
    set(TTS_OUTPUT_DIR ${CMAKE_CURRENT_SOURCE_DIR}/bin/linux-amd64)
    message(STATUS "Platform: Linux x64")
endif()

# RUNTIME: .exe / .dll   LIBRARY: .so / .dylib   ARCHIVE: .lib / .a
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY ${TTS_OUTPUT_DIR})
set(CMAKE_LIBRARY_OUTPUT_DIRECTORY ${TTS_OUTPUT_DIR})
set(CMAKE_ARCHIVE_OUTPUT_DIRECTORY ${TTS_OUTPUT_DIR})
message(STATUS "Output directory: ${TTS_OUTPUT_DIR}")

# 查找 OpenMP
find_package(OpenMP REQUIRED)

# 添加库子目录
add_subdirectory(lib)

# --------------------------
# 构建测试程序
# --------------------------
add_executable(${PROJECT_NAME}_test main.cpp)
target_include_directories(${PROJECT_NAME}_test PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/include
        ${CMAKE_CURRENT_SOURCE_DIR}/lib/src/header
)

# 添加编译选项
if(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|ARM64|arm64")
    target_compile_options(${PROJECT_NAME}_test PRIVATE 
        -O3 
        -march=armv8.2-a+fp16+rcpc+dotprod
        -mtune=cortex-a76 # RK3588 使用 Cortex-A76
        -ftree-vectorize
        -funroll-loops # 循环展开
    )
    message(STATUS "启用RK3588 ARM 编译优化")
else()
    target_compile_options(${PROJECT_NAME}_test PRIVATE -O3)
    message(STATUS "使用默认编译优化")
endif()

# 链接动态库 和 OpenMP 库
target_link_libraries(${PROJECT_NAME}_test PRIVATE
        summertts # 链接到动态库
)