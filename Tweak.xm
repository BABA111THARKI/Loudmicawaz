#import <AudioToolbox/AudioToolbox.h>
#import <substrate.h>
#include <math.h>

static OSStatus (*orig_AudioUnitRender)(AudioUnit, AudioUnitRenderActionFlags *, const AudioTimeStamp *, UInt32, UInt32, AudioBufferList *);

static float process(float x) {
    return tanhf(x * 80.0f) * 0.995f;
}

static OSStatus hook_AudioUnitRender(AudioUnit unit, AudioUnitRenderActionFlags *flags, const AudioTimeStamp *ts, UInt32 bus, UInt32 frames, AudioBufferList *ioData) {
    OSStatus status = orig_AudioUnitRender(unit, flags, ts, bus, frames, ioData);
    if (status != noErr || bus != 1 || !ioData || frames == 0) return status;

    for (UInt32 i = 0; i < ioData->mNumberBuffers; i++) {
        AudioBuffer *buf = &ioData->mBuffers[i];
        if (!buf->mData || buf->mNumberChannels == 0) continue;
        UInt32 bytesPerSample = buf->mDataByteSize / (frames * buf->mNumberChannels);

        if (bytesPerSample == 4) {
            float *f = (float *)buf->mData;
            UInt32 count = buf->mDataByteSize / 4;
            if (count > 0 && fabsf(f[0]) <= 1.0f) {
                for (UInt32 j = 0; j < count; j++) f[j] = process(f[j]);
            } else {
                int32_t *s = (int32_t *)buf->mData;
                for (UInt32 j = 0; j < count; j++) {
                    s[j] = (int32_t)(process(s[j] / 2147483648.0f) * 2147483647.0f);
                }
            }
        } else if (bytesPerSample == 2) {
            int16_t *s = (int16_t *)buf->mData;
            UInt32 count = buf->mDataByteSize / 2;
            for (UInt32 j = 0; j < count; j++) {
                s[j] = (int16_t)(process(s[j] / 32768.0f) * 32767.0f);
            }
        }
    }
    return status;
}

%ctor {
    MSHookFunction((void *)AudioUnitRender, (void *)hook_AudioUnitRender, (void **)&orig_AudioUnitRender);
}
