# Niklas Website Builder

Ein geführter Website-Workflow für KI-Coding-Agents (Kimi Code, Claude Code, Cursor — alles,
was `SKILL.md` versteht): **Interview → Design-Brief → One-Shot-Build → Medien → Quality-Gate.**
Das Ziel: Websites, die wunderschön aussehen UND konvertieren — ohne KI-Slop.

## Installation

```bash
npx skills add nikisge/kimi-design-skill
```

Oder manuell: die Ordner aus `skills/` nach `~/.agents/skills/` (bzw. `~/.claude/skills/`) kopieren.

Der Builder orchestriert drei weitere (kostenlose, Open-Source-) Skills — einmal mitinstallieren:

```bash
npx skills add Leonxlnx/taste-skill      # design-taste-frontend + redesign-existing-projects
npx skills add nutlope/hallmark          # Design studieren (study) & auditieren (audit)
npx skills add oso95/scroll-world        # Scroll-Kino: "durch eine Welt fliegen"
```

## Benutzung

Im Projektordner einfach:

> **„Nutze niklas-website-builder — baue mir eine Website für …"**

Der Skill führt dich durch ein kurzes Interview (überspringbar mit „quick mode"), zeigt dir
einen Design-Brief, baut die komplette Seite in einem hochwertigen Durchgang und prüft sie
am Ende mit einem Design-Audit.

## Enthalten

| Skill | Aufgabe |
|---|---|
| `niklas-website-builder/` | Der Orchestrator — führt durch den ganzen Prozess |
| `media-gen/` | Bilder & Videos generieren, provider-agnostisch (fal.ai / Higgsfield / Stock) |

## Medien (optional)

`media-gen` erkennt automatisch, was da ist:
- **fal.ai** — `FAL_KEY` in die Umgebung oder eine `.env` im Projekt legen (Bild: nano-banana-2,
  Video: Seedance 2.0). ⚠️ Die `.env` gehört in die `.gitignore` — niemals committen.
- **Higgsfield CLI** — wenn `higgsfield` auf dem PATH ist.
- Sonst **Stock-Fallback** (Pexels/Unsplash) — es ist also kein Anbieter nötig, um loszulegen.

## Inspiration finden (die der Skill dir im Interview passend empfiehlt)

| Plattform | Empfehlung wenn … |
|---|---|
| [Land-book](https://land-book.com) | du eine konkrete Section (Hero, Pricing, Footer) oder eine Stilrichtung (Gradient, Brutalism, Big Type, Apple Style) suchst |
| [Godly](https://godly.website) | es um Animationen, Scroll-Effekte und „Wow" geht — bewegte Vorschauen statt Screenshots |
| [Lapa Ninja](https://www.lapa.ninja) | du erstmal Masse willst: 7.300+ Landingpages, frei, ohne Signup |
| [21st.dev](https://21st.dev) | du eine bestimmte Komponente suchst — AI-ready Prompt kopieren, fertig |
| [React Bits](https://reactbits.dev) | du animierte Hintergründe, Text- & Scroll-Effekte willst — Open Source, dauerhaft kostenlos |

## Credits

Dieses Repo enthält nur den Orchestrator und `media-gen`. Die eigentliche Design- und
Scroll-Kino-Arbeit stammt aus diesen großartigen Open-Source-Projekten (nicht von mir —
bitte dort Sterne dalassen):

- [taste-skill](https://github.com/Leonxlnx/taste-skill) von Leonxlnx (MIT) — die Anti-Slop-Design-Engine
- [hallmark](https://github.com/Nutlope/hallmark) von Nutlope (MIT) — Design studieren & auditieren
- [scroll-world](https://github.com/oso95/scroll-world) von oso95 (MIT) — die komplette
  Scroll-Kino-Methode (Stills → Kamera-Clips → Scrub-Engine). Im Original mit der Higgsfield
  CLI beschrieben; `media-gen` macht dieselbe Methode zusätzlich mit fal.ai oder jedem anderen
  Media-Provider nutzbar (siehe „scroll-world mit JEDEM Media-Provider" in
  `skills/media-gen/SKILL.md`)

## Lizenz

MIT — siehe [LICENSE](LICENSE).
