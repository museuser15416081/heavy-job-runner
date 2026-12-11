#!/bin/bash
set -euxo pipefail
mkdir -p out
nproc; free -h
sudo apt-get update -qq && sudo apt-get install -y -qq ffmpeg > /dev/null
# 1) whisper subtitle: faster-whisper small transcribe public JFK sample
pip install -q faster-whisper==1.2.1 "av>=12,<19"
curl -fL -o /tmp/jfk.flac https://github.com/openai/whisper/raw/main/tests/jfk.flac
python3 - <<'PY' | tee out/whisper.txt
from faster_whisper import WhisperModel
m = WhisperModel("small", device="cpu", compute_type="int8")
segs, info = m.transcribe("/tmp/jfk.flac")
text = " ".join(s.text.strip() for s in segs)
print("LANG", info.language)
print("TEXT", text)
assert "ask" in text.lower()
print("WHISPER_OK")
PY
# 2) video transcode + burn ass subtitle small clip
ffmpeg -y -v error -f lavfi -i testsrc=duration=3:size=640x360:rate=15 -f lavfi -i sine=frequency=440:duration=3 -c:v libx264 -c:a aac /tmp/in.mp4
printf '[Script Info]\nScriptType: v4.00+\n[V4+ Styles]\nFormat: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding\nStyle: Default,DejaVu Sans,24,&H00FFFFFF,&H000000FF,&H00000000,&H00000000,0,0,0,0,100,100,0,0,1,2,0,2,10,10,10,1\n[Events]\nFormat: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text\nDialogue: 0,0:00:00.00,0:00:03.00,Default,,0,0,0,,Halo dunia\n' > /tmp/sub.ass
ffmpeg -y -v error -i /tmp/in.mp4 -vf "ass=/tmp/sub.ass" -c:v libx264 -crf 20 -c:a copy out/video-cloud.mp4
ffprobe -v error -show_entries format=duration,size -of default=noprint_wrappers=1 out/video-cloud.mp4 | tee out/video-info.txt
# MoneyPrinterTurbo source reinstallable check (clone shallow, import config example exists)
git clone --depth 1 -q https://github.com/harry0703/MoneyPrinterTurbo.git /tmp/mpt && ls /tmp/mpt/requirements.txt /tmp/mpt/cli.py && echo MPT_SOURCE_OK | tee -a out/video-info.txt
# 3) image: rembg u2net cutout on generated image
pip install -q "rembg[cpu]" pillow
python3 - <<'PY' | tee out/image.txt
from PIL import Image, ImageDraw
im = Image.new("RGB", (400,400), (200,220,255))
d = ImageDraw.Draw(im); d.ellipse([120,80,280,320], fill=(220,60,60))
im.save("/tmp/in.png")
from rembg import remove, new_session
out = remove(Image.open("/tmp/in.png").convert("RGB"), session=new_session("u2net"))
out.save("out/image-cloud.png")
print("SIZE", out.size, "MODE", out.mode)
assert out.mode == "RGBA"
print("IMAGE_OK")
PY
ls -lh out/
echo TOOLCHAIN_CLOUD_OK
