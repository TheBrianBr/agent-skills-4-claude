---
name: editar-video-ffmpeg
description: Edita vídeo e áudio com FFmpeg, para cortar, juntar, virar vertical 9:16, mudar velocidade, pôr música, normalizar volume, comprimir, criar GIF ou miniatura e conferir o resultado. Use em qualquer pedido sobre um arquivo de vídeo ou som.
---
# Editar vídeo com FFmpeg

Requer `ffmpeg` e `ffprobe`. Mantenha o original intacto e use nomes de saída novos (`-n` recusa sobrescrever).

## Inspecionar primeiro
```bash
ffprobe -v error -show_entries format=duration,size:stream=codec_type,codec_name,width,height,r_frame_rate -of json entrada.mp4
```
Se não houver faixa de áudio, retire dos comandos os filtros e mapas de áudio.

## Receitas
Exportação padrão: `-c:v libx264 -crf 20 -preset medium -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart`.

Cortar com precisão (de 1 s até 4 s):
```bash
ffmpeg -n -ss 1 -to 4 -i entrada.mp4 -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac -movflags +faststart corte.mp4
```
Juntar dois vídeos de tamanhos diferentes:
```bash
ffmpeg -n -i a.mp4 -i b.mp4 -filter_complex "[0:v]scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:-1:-1,setsar=1,fps=30[v0];[1:v]scale=1280:720:force_original_aspect_ratio=decrease,pad=1280:720:-1:-1,setsar=1,fps=30[v1];[0:a]aresample=48000,aformat=channel_layouts=stereo[a0];[1:a]aresample=48000,aformat=channel_layouts=stereo[a1];[v0][a0][v1][a1]concat=n=2:v=1:a=1[v][a]" -map "[v]" -map "[a]" -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac junto.mp4
```
Vertical, cortando o centro (perde as laterais; confira se o assunto continua no quadro):
```bash
ffmpeg -n -i entrada.mp4 -vf "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1" -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac vertical.mp4
```
Vertical, mostrando tudo sobre fundo desfocado:
```bash
ffmpeg -n -i entrada.mp4 -filter_complex "[0:v]split[a][b];[a]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=20[bg];[b]scale=1080:-2[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,setsar=1[v]" -map "[v]" -map "0:a?" -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac vertical-fundo.mp4
```
Velocidade 2x:
```bash
ffmpeg -n -i entrada.mp4 -filter_complex "[0:v]setpts=PTS/2[v];[0:a]atempo=2[a]" -map "[v]" -map "[a]" -c:v libx264 -crf 20 -pix_fmt yuv420p -c:a aac rapido.mp4
```
Música que abaixa quando há fala:
```bash
ffmpeg -n -i entrada.mp4 -stream_loop -1 -i musica.mp3 -filter_complex "[0:a]asplit[fala][chave];[1:a]volume=0.35[m];[m][chave]sidechaincompress=threshold=0.03:ratio=8:attack=20:release=400[baixa];[fala][baixa]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.95[a]" -map 0:v -map "[a]" -c:v copy -c:a aac -shortest com-musica.mp4
```
Volume para redes sociais (cerca de -14 LUFS):
```bash
ffmpeg -n -i entrada.mp4 -af loudnorm=I=-14:TP=-1.5:LRA=11 -ar 48000 -c:v copy -c:a aac volume.mp4
```
Arquivo menor (aumente o CRF para reduzir mais):
```bash
ffmpeg -n -i entrada.mp4 -vf "scale=-2:720" -c:v libx264 -crf 28 -preset slow -pix_fmt yuv420p -c:a aac -b:a 96k menor.mp4
```
GIF e miniatura:
```bash
ffmpeg -n -t 3 -i entrada.mp4 -vf "fps=12,scale=480:-1,split[a][b];[a]palettegen[p];[b][p]paletteuse" clipe.gif
ffmpeg -n -ss 2 -i entrada.mp4 -frames:v 1 miniatura.png
```

## Conferir
```bash
ffmpeg -hide_banner -i entrada.mp4 -vf "blackdetect=d=0.5,freezedetect=n=-60dB:d=2" -af "silencedetect=n=-45dB:d=1.5,ebur128=framelog=quiet" -f null - 2>&1 | grep -E "black_start|freeze_start|silence_start| I:|Duration"
ffmpeg -n -i entrada.mp4 -vf "fps=1,scale=320:-1,tile=4x3" -frames:v 1 folha.png
```
A folha cobre 12 s a 1 quadro por segundo; em vídeos maiores use `fps=12/DURAÇÃO`. Olhe a imagem. Tela parada ou silêncio pode ser intencional.

Para Shorts, Reels e TikTok: 1080x1920, H.264 e AAC, sem texto importante no rodapé nem na borda direita. Limites de duração mudam; confirme na plataforma.
Use apenas música e imagens que o usuário possa publicar.
