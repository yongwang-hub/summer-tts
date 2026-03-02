#ifndef SUMMER_TTS_CAPI_H
#define SUMMER_TTS_CAPI_H

#ifdef __cplusplus
extern "C" {
#endif

// 不透明指针
typedef struct SummerTTS SummerTTS;

// 创建 TTS 实例
SummerTTS* SummerTTS_Create(const char* model_path);

// 销毁 TTS 实例
void SummerTTS_Destroy(SummerTTS* tts);

// 文本转 PCM (返回 int16_t 数据)
// 返回的 PCM 数据需要调用 SummerTTS_FreePcm 释放
void* SummerTTS_TextToPcm(SummerTTS* tts, const char* text, int* out_len, int speaker_id, float speed);

// 释放 PCM 数据
void SummerTTS_FreePcm(void* pcm);

#ifdef __cplusplus
}
#endif

#endif
