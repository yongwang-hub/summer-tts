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

# --------------------------
# 模型文件检查
# --------------------------
# 模型约 375 MB，不随仓库分发，作为附件放在 GitHub Release。
# 编译本身不需要模型，但运行测试程序需要，所以这里在配置阶段先检查并给出获取指引，
# 缺得一个不剩时直接终止配置，避免编译完跑起来才发现没模型。
set(SUMMERTTS_MODEL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/models"
    CACHE PATH "存放模型文件的目录")
set(SUMMERTTS_MODELS
        multi_speakers.bin
        single_speaker_mid.bin
        single_speaker_fast.bin
        single_speaker_english.bin
        single_speaker_english_fast.bin)

set(_models_found "")
set(_models_missing "")
foreach(_m IN LISTS SUMMERTTS_MODELS)
    if(EXISTS "${SUMMERTTS_MODEL_DIR}/${_m}")
        list(APPEND _models_found "${_m}")
    else()
        list(APPEND _models_missing "${_m}")
    endif()
endforeach()

if(NOT _models_found)
    string(REPLACE ";" ", " _missing_str "${_models_missing}")
    message(FATAL_ERROR
        "\n未找到任何模型文件，期望位置：${SUMMERTTS_MODEL_DIR}\n"
        "缺少：${_missing_str}\n"
        "\n模型不随仓库分发（约 375 MB），需从 GitHub Release 下载：\n"
        "  https://github.com/yongwang-hub/summer-tts/releases/tag/v1.0.0\n"
        "\n推荐用仓库自带脚本一键下载（自动校验 SHA256，可重复执行）：\n"
        "  Windows:     pwsh -File scripts/get_models.ps1\n"
        "              网络受限时：pwsh -File scripts/get_models.ps1 -Proxy http://127.0.0.1:7890\n"
        "  Linux/macOS: ./scripts/get_models.sh\n"
        "\n下载完成后重新运行 cmake；若模型放在别处，可用 -DSUMMERTTS_MODEL_DIR=<目录> 指定。\n")
endif()

if(_models_missing)
    string(REPLACE ";" ", " _missing_str "${_models_missing}")
    message(WARNING
        "模型目录中缺少 ${_missing_str}，其余 ${_models_found} 可用。\n"
        "缺失的文件可执行 scripts/get_models.ps1（或 .sh）补全，"
        "或将 -DSUMMERTTS_MODEL_DIR 指向包含完整模型的目录。")
endif()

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