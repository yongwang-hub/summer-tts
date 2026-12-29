# 模型文件目录

这个目录用来放运行所需的模型文件。文件体积较大（共约 375 MB），**不纳入版本控制**，需要从 Release 页面下载后放到这里：

<https://github.com/yongwang-hub/summer-tts/releases/tag/v1.0.0>

需要的文件：

| 文件 | 大小 | 下载地址 |
|---|---|---|
| multi_speakers.bin | 83.9 MB | [下载](https://github.com/yongwang-hub/summer-tts/releases/download/v1.0.0/multi_speakers.bin) |
| single_speaker_mid.bin | 86.3 MB | [下载](https://github.com/yongwang-hub/summer-tts/releases/download/v1.0.0/single_speaker_mid.bin) |
| single_speaker_fast.bin | 76.3 MB | [下载](https://github.com/yongwang-hub/summer-tts/releases/download/v1.0.0/single_speaker_fast.bin) |
| single_speaker_english.bin | 69.5 MB | [下载](https://github.com/yongwang-hub/summer-tts/releases/download/v1.0.0/single_speaker_english.bin) |
| single_speaker_english_fast.bin | 59.5 MB | [下载](https://github.com/yongwang-hub/summer-tts/releases/download/v1.0.0/single_speaker_english_fast.bin) |

放好之后的目录结构：

```
models/
├── README.md                        ← 本文件，用于占位
├── multi_speakers.bin
├── single_speaker_mid.bin
├── single_speaker_fast.bin
├── single_speaker_english.bin
└── single_speaker_english_fast.bin
```

本文件的作用只是让 `models/` 目录在仓库里存在，不参与编译。`cmake` 配置时会检查 `*.bin` 是否齐全，缺失会报错并提示下载地址。
