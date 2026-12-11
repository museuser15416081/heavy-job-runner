#!/bin/bash
set -euxo pipefail
mkdir -p out
# markitdown: convert md->? markitdown converts to markdown; test html file
pip install -q markitdown qrcode pillow
printf '<html><body><h1>Halo</h1><p>uji markitdown</p></body></html>' > /tmp/t.html
python3 -m markitdown /tmp/t.html | tee out/markitdown.txt
grep -qi halo out/markitdown.txt
# qr
python3 -c "import qrcode; qrcode.make('https://example.com').save('out/qr-cloud.png'); print('QR_OK')" | tee out/qr.txt
# XHS-Downloader source + public-only help (no login, no cookie)
git clone --depth 1 -q https://github.com/JoeanAmier/XHS-Downloader.git /tmp/xhs
ls /tmp/xhs/main.py /tmp/xhs/requirements.txt
pip install -q -r /tmp/xhs/requirements.txt || pip install -q httpx loguru rich
python3 /tmp/xhs/main.py --help > out/xhs-help.txt 2>&1 || true
head -20 out/xhs-help.txt
echo SMALLTOOLS_CLOUD_OK
