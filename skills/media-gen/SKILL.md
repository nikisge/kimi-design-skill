---
name: media-gen
description: Generate images and short videos (hero loops, section visuals) for websites, provider-agnostic. Use when a build needs real media assets — detects whichever backend is available (fal.ai key, Higgsfield CLI) and falls back to stock photos. Saves files into the project's assets/ folder.
---

# media-gen — Bilder & Videos für Website-Builds (Provider egal)

Erkenne den verfügbaren Backend in DIESER Reihenfolge und nutze den ersten Treffer:

## 1. fal.ai (wenn `FAL_KEY` gesetzt ist oder in einer `.env` steht — Projektordner zuerst, dann Home)
Nutze das mitgelieferte Script (liegt neben dieser SKILL.md):
```bash
<skill-dir>/falgen.sh <model-id> '<json-payload>' <projekt>/assets
```
- **Bild**: Model `fal-ai/nano-banana-2`, Payload `{"prompt":"…"}`
- **Video** (Default: Seedance 2.0): erst Still generieren, dann animieren mit
  `bytedance/seedance-2.0/fast/image-to-video`, Payload `{"prompt":"<kamerabewegung>","image_url":"<url des stills>"}` — die Still-URL steht in `assets/.falgen-last-response.json`
- Lokale Datei (z.B. ein per ffmpeg extrahierter Frame) als `image_url` nötig? →
  `<skill-dir>/falgen.sh --datauri frame.png` gibt eine data-URI aus, die fal.ai direkt akzeptiert.
- Kosten je Asset: Cents (Bild) bis ~$0,10–0,50 (Video). Max. ~6 Assets pro Build ohne Rückfrage.

## 2. Higgsfield CLI (wenn `higgsfield` auf dem PATH ist)
Nutze die Higgsfield-CLI-Befehle für Stills + Camera-Flights (Nutzer hat dort Credits).
Gleiche Regel: Ergebnisse nach `<projekt>/assets/`, max. ~6 Assets ohne Rückfrage.

## 3. Fallback: Stock
Kein Backend verfügbar → hochwertige Pexels/Unsplash-Fotos direkt per URL einbinden
(Architektur/Abstract/Tech funktionieren gut). Bei Videos: auf CSS/Canvas-Animation ausweichen
statt schlechte Stock-Loops zu erzwingen.

## scroll-world mit fal.ai (statt Higgsfield CLI)
Der scroll-world-Skill beschreibt seine Generierungs-Befehle mit der Higgsfield CLI — die
**Methode** (Stills → Kamera-Clips → frame-identische Übergaben → Scrub-Engine) ist aber
anbieterunabhängig. So fährst du sie über fal.ai:
- **Stills**: ein Bild pro Szene via `fal-ai/nano-banana-2`, alle mit derselben Style-Preamble
  (genau wie im scroll-world-Skill beschrieben).
- **Kamera-Clips**: Architektur A („continuous forward take") aus dem scroll-world-Skill wählen —
  sie braucht nur ein **Startbild** pro Leg. Leg 0: Still als `image_url`. Jedes weitere Leg:
  letzten Frame des vorherigen Clips mit ffmpeg extrahieren
  (`ffmpeg -sseof -0.15 -i leg_i.mp4 -frames:v 1 leg_i_last.png`) und via `--datauri` als
  `image_url` übergeben. Seams bleiben frame-identisch → nahtlos.
- **Architektur B** (Dive + Connector) braucht Start- UND Endframe pro Connector — nur nutzen,
  wenn der gewählte fal-Endpoint End-Frame-Conditioning anbietet; im Zweifel Architektur A.
- Alles Weitere (Encoding-Settings, Scrub-Engine, Seam-QA) unverändert aus dem
  scroll-world-Skill übernehmen — die Engine ist reines Vanilla-JS und fragt nicht, woher die
  Clips kommen.

## Regeln
- Prompts für Assets: konkret, stilistisch konsistent zur Design-Richtung des Builds
  (dunkel/hell, Farbakzent, Material), IMMER „no text" bei Bildern.
- Videos als stumme Loops einbinden (`<video autoplay muted loop playsinline>`), Poster-Bild setzen.
- Dateien sinnvoll benennen/umbenennen (hero-loop.mp4, projekt-1.jpg …).
- `.env` mit dem `FAL_KEY` gehört in die `.gitignore` — niemals committen.
