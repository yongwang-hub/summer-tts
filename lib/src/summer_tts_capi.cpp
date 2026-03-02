#include "summer_tts_capi.h"
#include "SynthesizerTrn.h"
#include "utils.h"
#include <cstring>

struct SummerTTS {
    SynthesizerTrn* synthesizer;
    float* model_data;
    int32_t model_size;
};

SummerTTS* SummerTTS_Create(const char* model_path) {
    if (!model_path) return nullptr;
    
    SummerTTS* tts = new SummerTTS();
    
    // 加载模型
    tts->model_size = ttsLoadModel(model_path, &tts->model_data);
    if (tts->model_size <= 0 || !tts->model_data) {
        delete tts;
        return nullptr;
    }
    
    // 创建合成器
    try {
        tts->synthesizer = new SynthesizerTrn(tts->model_data, tts->model_size);
    } catch (...) {
        tts_free_data(tts->model_data);
        delete tts;
        return nullptr;
    }
    
    return tts;
}

void SummerTTS_Destroy(SummerTTS* tts) {
    if (!tts) return;
    
    delete tts->synthesizer;
    tts_free_data(tts->model_data);
    delete tts;
}

void* SummerTTS_TextToPcm(SummerTTS* tts, const char* text, int* out_len, int speaker_id, float speed) {
    if (!tts || !text || !out_len) return nullptr;
    
    int32_t ret_len = 0;
    int16_t* wav_data = tts->synthesizer->infer(text, speaker_id, speed, ret_len);
    
    if (!wav_data || ret_len <= 0) {
        *out_len = 0;
        return nullptr;
    }
    
    // 分配内存并拷贝
    size_t bytes = ret_len * sizeof(int16_t);
    int16_t* result = (int16_t*)malloc(bytes);
    if (result) {
        memcpy(result, wav_data, bytes);
        *out_len = ret_len;
    } else {
        *out_len = 0;
    }
    
    // 释放 SummerTTS 返回的数据
    tts_free_data(wav_data);
    
    return result;
}

void SummerTTS_FreePcm(void* pcm) {
    if (pcm) free(pcm);
}