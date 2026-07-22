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

## scroll-world mit JEDEM Media-Provider (Higgsfield nativ · fal.ai · andere)
Der scroll-world-Skill ([oso95/scroll-world](https://github.com/oso95/scroll-world), MIT — nicht
von uns, dort steht die ganze Methode) beschreibt seine Generierungs-Befehle mit der Higgsfield
CLI. Die **Methode selbst** (Stills → Kamera-Clips → frame-identische Übergaben → Scrub-Engine)
ist anbieterunabhängig. Regel:

- **Higgsfield CLI vorhanden** → dem scroll-world-Skill einfach wörtlich folgen (nativer Weg,
  inkl. Architektur B mit Connectors).
- **Kein Higgsfield** → derselbe Skill, nur die Generierungs-Schritte über einen anderen
  Provider. Dafür reicht dieser **Provider-Vertrag** — jeder Anbieter, der ihn erfüllt, kann
  scroll-world fahren:
  1. Ein **Bildmodell** für die Szenen-Stills (fal.ai: `fal-ai/nano-banana-2`) — ein Bild pro
     Szene, alle mit derselben Style-Preamble.
  2. Ein **Image-to-Video-Modell, das ein Startbild akzeptiert** (fal.ai:
     `bytedance/seedance-2.0/fast/image-to-video` mit `image_url`) — damit **Architektur A**
     („continuous forward take") aus dem scroll-world-Skill wählen: Leg 0 startet vom Still,
     jedes weitere Leg vom **per ffmpeg extrahierten letzten Frame** des vorherigen Clips
     (`ffmpeg -sseof -0.15 -i leg_i.mp4 -frames:v 1 leg_i_last.png`) — bei fal.ai via
     `--datauri` als `image_url` übergeben. Seams bleiben frame-identisch → nahtlos.
  3. **Nur für Architektur B** (Dive + Connector) braucht das Videomodell zusätzlich
     End-Frame-Conditioning. Bietet der Provider das nicht an → Architektur A nehmen (der
     Skill empfiehlt sie ohnehin für die meisten Fälle).
- Alles Weitere (Prompts, Encoding-Settings, Scrub-Engine, Seam-QA) unverändert aus dem
  scroll-world-Skill übernehmen — die Engine ist reines Vanilla-JS und fragt nicht, woher die
  Clips kommen.

## Regeln
- Prompts für Assets: konkret, stilistisch konsistent zur Design-Richtung des Builds
  (dunkel/hell, Farbakzent, Material), IMMER „no text" bei Bildern.
- Videos als stumme Loops einbinden (`<video autoplay muted loop playsinline>`), Poster-Bild setzen.
- Dateien sinnvoll benennen/umbenennen (hero-loop.mp4, projekt-1.jpg …).
- `.env` mit dem `FAL_KEY` gehört in die `.gitignore` — niemals committen.
