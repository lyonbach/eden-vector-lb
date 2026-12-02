# Eden Vector — Logo ve ikon

- `eden-vector-logo.png`, fırçalanmış titanyum yazıyı rota amblemiyle birleştiren şeffaf başlık logosudur.
- `eden-vector-emblem.png`, yazısız rota amblemidir. Turkuaz ışıklı zırh, kesik yörünge ve kehribar hedef yıldızı küçük ölçülerde de ayrılır.
- `eden-vector-app-icon.png` 1024×1024 opak uygulama ikonudur.
- `android-foreground-v1.png`, `android-background-v1.png` ve `android-monochrome-v1.png` 432×432 Android uyarlanabilir ikon katmanlarıdır.
- `eden-vector-splash.png` 1600×900 yatay açılış görselidir.

`godot/tools/build_branding.gd` temel çizimlerden Android ikon katmanlarını ve açılış görselini oluşturur.

Yerleşik ImageGen aracıyla üretilen ana kompozisyon logo ve amblem için ayrı ölçülerde kesildi.

<details>
<summary>ImageGen üretim komutu</summary>

```text
Use case: logo-brand. Create the FINAL transparent production wordmark and crest for EDEN VECTOR, an original cinematic arcade space shooter about humanity’s last fleet seeking a new home. A single very wide horizontal logo asset only, centered, with 6 percent clear padding. A self-contained, almost square emblem is on the LEFT 32 percent, completely separate from the title, with a generous clean transparent gap. The RIGHT 63 percent is a wide bold title in two stacked lines, exactly "EDEN" on the upper line and "VECTOR" on the lower line (E-D-E-N, V-E-C-T-O-R). One logo, no layout grid or alternative versions.

Give it the quality of a hero title on a serious retro space shooter. Crest: a powerful faceted spacecraft/trajectory spear rising toward the upper right, flanked by two broad armored broken orbit arcs with a single tiny distant amber navigation star at one break. Broad directional lines, readable central negative space and symmetry of mass. Capture a highly specific machine-cut titanium construction with a few thick interlocking plates, brushed metal, bevels that catch light, tiny scuffs at the edges, a deep petrol-silver shadow side, vivid mint-teal luminous seams and one controlled amber accent. Use only a few details, arranged on the big forms so the crest remains identifiable at 60 px. No starscape, no blue fog, no environment.

Title: custom drawn letters, heavy industrial futuristic type, large thick readable strokes with strong spaces and subtly angled cuts. Beveled letters with real titanium volume, crisp silver highlights, charcoal inner shadows, an extremely restrained teal edge. The lower word can have a stronger teal metallic tint. Make the words easy to read on a dark backdrop, with the sheen drawn into the letters rather than floating behind them. Cool sci-fi palette with just one warm amber accent on the crest. Clear alpha outside and between graphic objects, no ground plane, outside shadow, checker pattern, rectangle, mockup, slogan, watermarks, extra letters or microtext. Respect the transparent silhouette and keep the crest physically separable from the title. Entire logo well inside frame.
```

</details>
