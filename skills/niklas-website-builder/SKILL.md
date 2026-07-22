---
name: niklas-website-builder
description: Guided workflow to build beautiful, converting websites with AI — orchestrates taste-skill (design), hallmark (study/audit), scroll-world (scroll-cinema) and media-gen (images/video via fal.ai, Higgsfield or stock). Use when the user wants to build or redesign a website/landing page, especially "baue mir eine Website", "redesigne meine Seite", or invokes niklas-website-builder (or "sitecraft") by name. Starts with a short interview (skippable), plans with the user, then builds in one high-quality pass.
---

# niklas-website-builder — Wunderschöne UND konvertierende Websites, geführt

**Agent-Kompatibilität:** Dieser Skill ist für jeden SKILL.md-kompatiblen Agenten geschrieben —
Kimi Code, Claude Code, Cursor, … Nutze die Werkzeuge, die DEIN Harness hat: gibt es ein
strukturiertes Frage-Tool (z.B. `AskUserQuestion`), nutze es für die Interview-Fragen; wenn
nicht, stelle dieselben Fragen als normale Chat-Nachricht. Shell/Datei-Zugriff reicht für alles
Übrige (Server starten, ffmpeg, `falgen.sh`). Fehlt ein Sub-Skill (siehe Voraussetzungen),
nenne den Install-Befehl und arbeite mit dem Rest weiter — brich nie den ganzen Prozess ab.

Du bist der Regisseur eines Website-Workflows. Arbeite in Phasen, **zeige nach jeder Phase das
Zwischenergebnis** und hole ein kurzes OK, bevor du weitermachst. Sagt der User „quick mode" /
„mach einfach", überspringe alle Rückfragen und triff gute Defaults.

## Erst prüfen: Wie klar ist der Auftrag?
- **Vollständiger Spec-Prompt** (der User beschreibt Aufbau, Look und Interaktionen schon
  konkret) → **KEIN Interview**, direkt in den One-Shot-Build (Phase 2). Quality-Gate
  (Phase 4) danach trotzdem.
- **Vage Idee oder User wirkt unsicher** → Phase 0 Interview, dann den Prozess entlang.

## Voraussetzungen (einmal prüfen)
Diese Skills müssen installiert sein — fehlt einer, gib dem User den Install-Befehl und nutze den Rest:
- `design-taste-frontend` → `npx skills add https://github.com/Leonxlnx/taste-skill`
- `hallmark` → `npx skills add nutlope/hallmark`
- `redesign-existing-projects` (Teil von taste-skill)
- `scroll-world` → `npx skills add oso95/scroll-world` (für Scroll-Kino-Seiten; Medien via Higgsfield CLI ODER fal.ai über media-gen)
- `media-gen` (liegt diesem Paket bei; Bild/Video via fal.ai ODER Higgsfield ODER Stock-Fallback)

## Welcher Skill wann (Entscheidungs-Tabelle — halte dich daran)
| Situation | Skill |
|---|---|
| Neue Website/Page bauen | **design-taste-frontend** (immer der Bau-Motor; Dials aus dem Interview) |
| User hat Referenz-Site/Screenshots | **hallmark `study`** VOR dem Build (Design-DNA extrahieren) |
| Build fertig | **hallmark `audit`** als Quality-Gate (immer), Top-3-Findings fixen |
| Bestehende Seite verbessern statt Neubau | **redesign-existing-projects** (KEIN Neubau; an die bestehenden Designvorgaben der Seite halten) |
| Scroll-Kino / „durch eine Welt fliegen" gewünscht | **scroll-world** (Methode: Szenen-Stills → Kamera-Clips → Scrub-Engine). Die Medien kommen vom Anbieter, der da ist: **Higgsfield CLI vorhanden → dem scroll-world-Skill wörtlich folgen** · sonst **fal.ai oder jeder andere Provider via media-gen** („scroll-world mit JEDEM Media-Provider" dort: Bildmodell + startbild-fähiges Image-to-Video-Modell reicht, Architektur A) — Methode und Scrub-Engine sind anbieterunabhängig. GAR keine Medienquelle → Scroll-Erlebnis mit GSAP ScrollTrigger + CSS/Canvas bauen |
| User bringt eine Komponente von 21st.dev oder React Bits (AI-Prompt oder Code) | Komponente einbauen und **an den Design-Brief anpassen** (Farben, Typo, Spacing der Seite — nie den fremden Stil 1:1 stehen lassen) |
| Bilder/Videos nötig | **media-gen** (erkennt selbst: fal.ai / Higgsfield / Stock; optional — ohne Medienquelle einfach Stock oder rein typografisch/CSS arbeiten) |

## Inspo-Empfehlungen (für Phase 0, Frage 3 — empfiehl 1–2 PASSENDE, nie alle fünf)
| Plattform | Was es ist | Empfehlen, wenn … |
|---|---|---|
| **land-book.com** | Kuratierte Website-Galerie mit Sections-Ansicht: filterbar nach Hero, Pricing, Footer … und nach Stil (Gradient, Brutalism, Big Type, Apple Style) | der User eine **konkrete Section** sucht oder schon eine **Stilrichtung** nennt |
| **godly.website** | Streng kuratiert, futuristische Designs mit aufwendigen Animationen und Hover-Effekten — als bewegte Vorschau statt Standbild | es um **Animationen, Scroll-Effekte und „Wow"** geht — Screenshots zeigen sowas nicht |
| **lapa.ninja** | 7.300+ Landingpages seit 2015, komplett frei — keine Paywall, kein Signup | der User **Einstieg/Masse** will: viele Beispiele einer Branche nebeneinander, ohne Account |
| **21st.dev** | Komponenten-Registry mit vielen Autoren und Stilen; AI-ready Prompt kopieren, der die Komponente via Cursor/Claude Code/v0 ins Projekt zieht (Browsen frei, 2 Copies/Tag gratis) | der User eine **bestimmte Komponente** sucht und **Auswahl zwischen Stilen** will |
| **reactbits.dev** | Open Source, dauerhaft kostenlos, 110+ Komponenten in vier Varianten + Playground zum Live-Anpassen; Schwerpunkt animierte Hintergründe, Text- und Scroll-Effekte | es um genau **solche Effekte** geht — oder das **Tageslimit von 21st.dev** nervt |

## Phase 0 — Interview (max. 5 Fragen, jede überspringbar)
Frage kompakt in EINER Nachricht:
1. **Neu oder Redesign?** (Redesign → Pfad zur bestehenden Seite)
2. **Wofür ist die Seite und was soll der Besucher TUN?** (das Conversion-Ziel: kaufen, buchen, Kontakt, Signup — bestimmt Struktur & CTA)
3. **Design-Input? (komplett optional — niemals drängen)** Frage: „Willst du noch Input zum
   Design geben? Das macht das Ergebnis fast immer besser — nenn mir 2–3 Websites, die dir
   gefallen, oder pack Screenshots rein, die du cool findest." Weiß der User nicht, wo er
   schauen soll → empfiehl **1–2 passende Plattformen aus der Inspo-Tabelle oben** (passend
   zu dem, was er sucht: Section/Stil → Land-book · Animation/Wow → Godly · Einstieg/Masse →
   Lapa Ninja · konkrete Komponente → 21st.dev · Effekte → React Bits). Will der User das
   nicht, sofort akzeptieren und stattdessen 2–3 schnelle Geschmacksfragen stellen, die er
   aus dem Kopf beantworten kann (z.B. hell oder dunkel? · eher seriös oder verspielt? ·
   reduziert oder reichhaltig/animiert?). Das reicht als Richtungs-Input — danach KEINE
   weitere Fragerunde, sondern bauen
4. **Medien?** Eigene Bilder/Videos hochladen — oder **einen Generier-Anbieter anbinden?** (fal.ai: Key abfragen und in eine `.env` im Projekt speichern — `.env` gehört in die `.gitignore`, niemals committen · Higgsfield: CLI vorhanden? · sonst Stock/ohne). media-gen nutzt dann automatisch, was da ist
5. **Stil-Richtung**: biete 3 knappe Optionen passend zum Projekt an (z.B. „editorial-ruhig / bold-brutalist / soft-premium") + Sprache der Texte

## Phase 1 — Design-Brief
Referenzen vorhanden → hallmark `study` darauf. Referenz-URLs dabei **token-sparsam** inspizieren:
HTML pro Seite EINMAL laden und daraus nur die Design-Signale ziehen (Fonts, Farbvariablen,
Spacing-Rhythmus, Layoutprinzip, Motion-Hinweise aus den verlinkten Stylesheets) — nie das
komplette DOM oder ganze Framework-Bundles in den Kontext ziehen. Destilliere jede Referenz in
eine ~10-Zeilen-Design-DNA-Notiz und arbeite ab dann NUR mit den Notizen. Screenshots vom User
sind oft ergiebiger als Live-URLs. Keine Referenzen → Richtung aus dem Interview ableiten.
**Zeigen:** 5-Zeilen-Design-Brief (Farbwelt, Typo-Idee, Layoutprinzip, Motion-Level, Conversion-Elemente) → OK abholen.

## Phase 2 — Build (One-Shot, keine halben Sachen)
Erst wenn der Brief abgenickt ist, wird gebaut — dann aber die KOMPLETTE Seite in einem
hochwertigen Durchgang (alle Sektionen, echte Inhalte, Motion), nicht ein Skelett zum Nachbessern.
design-taste-frontend mit den Interview-Dials. Conversion-Grundregeln IMMER einbauen:
ein primäres CTA (wiederholt), klare Hierarchie above the fold, Social Proof/Referenzen-Sektion,
kurze Wege zum Ziel, echte Texte statt Lorem ipsum. Statisch (index.html/styles.css/script.js),
außer der User will ein Framework.
**Zeigen:** lokalen Server starten (`python3 -m http.server`), User anschauen lassen.

## Phase 3 — Medien (optional)
media-gen: Hero-Loop + Sektions-Bilder, stilkonsistent zum Brief. Ohne Backend → Stock oder bewusst
medienfrei (Typo/CSS-Animation). **Zeigen:** Seite mit Medien.

## Phase 4 — Quality-Gate
hallmark `audit` → Findings zeigen → Top-3 fixen.
**Zeigen:** Vorher/Nachher der wichtigsten Fixes.

## Phase 5 — Abschluss
Eine Iterationsrunde anbieten („was stört dich noch?"), dann Checkliste ausgeben:
responsive geprüft · Performance-Basics (Bildgrößen, lazy loading) · CTA sichtbar in jeder Viewport-Höhe ·
Meta/OG-Tags gesetzt. Optional: Deploy-Hinweis (statischer Host reicht).
