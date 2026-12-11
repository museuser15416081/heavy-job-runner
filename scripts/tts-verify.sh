#!/bin/bash
set -euxo pipefail
mkdir -p out
nproc; free -h; df -h / | tail -1
sudo apt-get update -qq && sudo apt-get install -y -qq ninja-build ffmpeg > /dev/null
git clone --depth 1 https://github.com/Edge0-AI/Audio8_TTS.git Audio8_TTS
cd Audio8_TTS
git clone https://github.com/ggml-org/llama.cpp.git vendor/llama.cpp
git -C vendor/llama.cpp checkout d854d98bae598388ecea1ed84396587e5edc326d
python3 llama_cpp/prepare.py --source vendor/llama.cpp
cmake -S vendor/llama.cpp -B build/audio8-cpu -G Ninja -C llama_cpp/cmake/common.cmake '-DCMAKE_INSTALL_RPATH=$ORIGIN/../lib' > cmake.log 2>&1 || { tail -50 cmake.log; exit 1; }
cmake --build build/audio8-cpu --parallel 4 --target llama-tts llama-server > build.log 2>&1 || { tail -50 build.log; exit 1; }
cmake --install build/audio8-cpu --prefix "$PWD/stage/audio8-cpu" --component Audio8Runtime
ls -la stage/audio8-cpu/bin/
# download model bundle 3.76GB
BASE=https://huggingface.co/Edge0/Audio8-TTS-Realistic-Air/resolve/main/llama-cpp
mkdir -p model/Audio8-TTS-Realistic-Air/llama-cpp/models
cd model/Audio8-TTS-Realistic-Air/llama-cpp
for f in README.md LICENSE NOTICE SHA256SUMS audio8-runtime.json conversion-manifest.json; do curl -fL --retry 3 -o "$f" "$BASE/$f"; done
for f in slow-f32.gguf fast-f32.gguf codebook_embeddings.f32 audio8-realistic-codec-f32.gguf; do curl -fL --retry 3 -o "models/$f" "$BASE/models/$f"; done
ls -lh models/
cd ../../../..
time stage/audio8-cpu/bin/llama-tts --audio8-model-dir model/Audio8-TTS-Realistic-Air/llama-cpp --text "Halo, ini uji suara dari server awan." --output ../out/tts-cloud.wav --gpu-layers 0 --threads 4 --seed 0 --max-frames 512
cd ..
ls -lh out/
ffprobe -v error -show_entries format=duration,size -of default=noprint_wrappers=1 out/tts-cloud.wav | tee out/tts-info.txt
echo TTS_CLOUD_OK
