# Galaxy Miner — Logo varlıkları v1

Yerleşik Imagegen aracıyla üretildi; CLI/API kullanılmadı. Tasarım, oyunun turkuaz HUD rengi, kaynak keşfi ve arcade uzay gemisi kimliğine dayanır.

- `galaxy-miner-logo-v1.png`: GALAXY MINER başlıklı ana logo, şeffaf PNG.
- `galaxy-miner-emblem-v1.png`: aynı gemi/kristal tasarımının yazısız, şeffaf amblemi.

1.0.1'de ana menü, uçuş amblemi, proje simgesi, mobil açılış ekranı ve tarayıcı prototipinde kullanılır. Eski SVG kaynakları tarihsel dosya olarak korunur.

- `galaxy-miner-app-icon-v1.png`: opak, kare1024×1024 uygulama simgesi; Imagegen uyarlaması.
- `android-foreground-v1.png`, `android-background-v1.png`, `android-monochrome-v1.png`:432×432 normal/temalı Android simge katmanları; amblem kritik264px daire içinde kalır.
- `galaxy-miner-splash-v1.png`:1600×900 yatay açılış ekranı.

`tools/build_branding.gd` seçilmiş görselleri platform çözünürlüğüne ölçekler, opak simgeyi RGB olarak yazar ve amblemi Android güvenli alanına yerleştirir. Tasarım dosyaları yeniden çizilmez. Kaynaklar: [Godot Android simgeleri](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html#providing-launcher-icons), [iOS dışa aktarma seçenekleri](https://docs.godotengine.org/en/4.7/classes/class_editorexportplatformios.html), [açılış ayarları](https://docs.godotengine.org/en/4.7/classes/class_projectsettings.html#class-projectsettings-property-application-boot-splash-image).

## Ana logo — tam üretim istemi

```text
Use case: logo-brand
Asset type: production title logo for the mobile arcade space shooter GALAXY MINER, on a genuinely transparent background.
Primary request: Create one exceptionally polished, original, memorable game logo that feels like an exhilarating late-1980s/early-1990s Amiga arcade space shooter brought into a refined cyberpunk future. This game follows humanity's last mineral-mining exploration fleet through dangerous galaxies.
Design: a compact distinctive emblem above the title, combining the sharp swept wings of a small spacecraft and a faceted luminous mineral crystal at its heart. The crystal should feel like the vessel's energy core. Use a simple bold silhouette and deliberate negative space, recognisable as a small app emblem; not a generic esports mascot. Beneath it, large custom angular lettering on two lines: GALAXY above MINER. Both lines visually balanced, very clear at phone size, integrated into one cohesive title lockup.
Text (verbatim, only this text): "GALAXY" "MINER". Spell G-A-L-A-X-Y and M-I-N-E-R exactly. No subtitle, year, slogan, registration mark or other text.
Style: precise graphic design with restrained machined-metal bevels, excellent clean typography, confident wide letterforms, a few intentional cuts in the letters, energetic but disciplined. Cool silver/titanium lettering, mint turquoise and icy cyan crystal light, tiny warm amber engine accents. Palette matches a dark navy space game with mint HUD. Small controlled luminous edges, not a broad foggy glow. Original lettering, no imitation of an existing franchise.
Composition: single centered logo, wide landscape canvas, clear padding around every edge; logo occupies most of canvas but no cropping. All emblem and text fully visible. Production PNG cutout for use over dark space art.
Constraints: truly transparent alpha around and inside the logo; no black rectangle, no starscape, no environment, no mockup, no multiple options, no presentation sheet, no watermark. Keep fine detail subordinate to strong shapes. Make it sophisticated, striking, readable, and immediately recognisable.
```

## Amblem — tam düzenleme istemi

Girdi: `galaxy-miner-logo-v1.png`.

```text
Use case: precise-object-edit / logo-brand.
Input image 1 is the approved design reference and edit target: the newly created GALAXY MINER title logo.
Create a separate textless emblem asset from THIS exact identity. Remove every letter and all typography. Keep the upper spacecraft-and-crystal crest: its tall luminous faceted turquoise mineral core, symmetrical sharp swept metal wings, silver/titanium plates, tiny warm amber engine accents and cyan edges. Preserve its distinctive silhouette, crystal facets, proportions and metal finish; do not invent a different logo. Complete any lower tip/wing edges previously touching the title lettering naturally and cleanly.
Output: one centered, isolated crest on a genuinely transparent square canvas with generous transparent margin (about 10 percent) around all extremities. Keep the entire crest inside the frame. Crisp production quality, strong silhouette and restrained edge glow. No background, no shadow rectangle, no stars, no text of any kind, no border, no mockup, no watermark. This is the companion symbol to the title logo for the same arcade space shooter.
```
