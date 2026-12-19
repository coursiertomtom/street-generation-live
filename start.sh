#!/usr/bin/env bash
set -euo pipefail

: "${RADIO_STREAM_URL:?Set RADIO_STREAM_URL in Render environment}"
: "${YOUTUBE_STREAM_KEY:?Set YOUTUBE_STREAM_KEY in Render environment}"

RTMP_URL="rtmp://a.rtmp.youtube.com/live2/${YOUTUBE_STREAM_KEY}"

# Generate a red/black animated radio visual with an audio-reactive spectrum.
# The Radio Flow public stream is used as input only; AutoDJ is not modified.
exec ffmpeg -hide_banner -loglevel warning -re \
  -f lavfi -i "color=c=#080808:s=1280x720:r=25,drawgrid=width=80:height=80:thickness=1:color=#300000@0.35" \
  -i "${RADIO_STREAM_URL}" \
  -filter_complex "[0:v]drawbox=x=0:y=0:w=1280:h=10:color=#d00000:t=fill,drawbox=x=0:y=690:w=1280:h=30:color=#b00000@0.85:t=fill,drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:text='STREET GENERATION':fontcolor=white:fontsize=58:x=(w-text_w)/2:y=210,drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf:text='RADIO  •  DJ MIX  •  LIVE 24/7':fontcolor=#ff3030:fontsize=28:x=(w-text_w)/2:y=300,drawtext=fontfile=/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf:text='LIVE':fontcolor=white:fontsize=42:x=(w-text_w)/2:y=520[vbase];[1:a]aresample=async=1:first_pts=0,asplit=2[aout][avis];[avis]showspectrum=s=1280x150:mode=combined:color=intensity:scale=log:slide=scroll:saturation=1,format=rgba,colorchannelmixer=aa=0.9[spec];[vbase][spec]overlay=0:390,format=yuv420p[v]" \
  -map "[v]" -map "[aout]" \
  -c:v libx264 -preset veryfast -tune zerolatency -r 25 -g 50 -b:v 2500k -maxrate 2500k -bufsize 5000k \
  -c:a aac -b:a 128k -ar 44100 -f flv "${RTMP_URL}"
