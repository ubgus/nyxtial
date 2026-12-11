# Ambient clock fonts

Digit-and-colon subsets of five Google Fonts families, used only by the
Ambient desktop clock (`background.desktopClock.ambientFont`). The Classic
clock is unchanged.

## Provenance

All files come from the Google Fonts repository at the single pinned revision
[`97b86ff6f36da243cc5de16185f9e82eebec2970`](https://github.com/google/fonts/tree/97b86ff6f36da243cc5de16185f9e82eebec2970).

| Family | Upstream path | Bundled file |
| --- | --- | --- |
| Oxanium | `ofl/oxanium/Oxanium[wght].ttf` | `Oxanium.ttf` |
| Dela Gothic One | `ofl/delagothicone/DelaGothicOne-Regular.ttf` | `DelaGothicOne.ttf` |
| Rubik Glitch | `ofl/rubikglitch/RubikGlitch-Regular.ttf` | `RubikGlitch.ttf` |
| Rampart One | `ofl/rampartone/RampartOne-Regular.ttf` | `RampartOne.ttf` |
| Yuji Boku | `ofl/yujiboku/YujiBoku-Regular.ttf` | `YujiBoku.ttf` |

Oxanium is the variable font; the `wght` axis is kept so the clock's Medium
weight still applies. The other four are static regular faces.

## License

Each font remains under the SIL Open Font License 1.1, with its upstream
copyright notice in the matching `*-OFL.txt`. None of the upstream licenses
declares a Reserved Font Name, so the subsets keep the advertised family
names. Each subset only removes glyphs; the font names are not changed.

## Reproduction

```sh
rev=97b86ff6f36da243cc5de16185f9e82eebec2970
base=https://raw.githubusercontent.com/google/fonts/$rev/ofl

curl -fL "$base/oxanium/Oxanium%5Bwght%5D.ttf" -o Oxanium.ttf
curl -fL "$base/delagothicone/DelaGothicOne-Regular.ttf" -o DelaGothicOne.ttf
curl -fL "$base/rubikglitch/RubikGlitch-Regular.ttf" -o RubikGlitch.ttf
curl -fL "$base/rampartone/RampartOne-Regular.ttf" -o RampartOne.ttf
curl -fL "$base/yujiboku/YujiBoku-Regular.ttf" -o YujiBoku.ttf

for font in Oxanium DelaGothicOne RubikGlitch RampartOne YujiBoku; do
    pyftsubset "$font.ttf" --output-file="subset-$font.ttf" \
        --unicodes="U+0030-0039,U+003A" --layout-features='' \
        --name-IDs='*' --name-languages='*' \
        --notdef-glyph --recommended-glyphs
done
```

Verify coverage after subsetting:

```sh
python - <<'EOF'
from fontTools.ttLib import TTFont
for name in ("Oxanium", "DelaGothicOne", "RubikGlitch", "RampartOne", "YujiBoku"):
    cmap = TTFont(f"{name}.ttf").getBestCmap()
    missing = [c for c in "0123456789:" if ord(c) not in cmap]
    print(name, "missing:", missing)
EOF
```

Each bundled file should report no missing glyphs.

## Subset checksums

```text
d15cf361808ed2a5c45af7ee4ef69815cf8f71fa84b89cfc76a457b62a44494e  DelaGothicOne.ttf
c695591873291284972fdc05056123a83eda26bfe36dca2f0b8bc85a6425e880  Oxanium.ttf
7d5a5e9d4137141387d0eb2af40243f7820e0db951f673a94f7b90273fd5ccbb  RampartOne.ttf
aa309b6365716d9ccd4540ca3d574ebb2df3be622b6755347d57374911f03eeb  RubikGlitch.ttf
54a86530376e996f9ef5bdbab2f1345b51f7d1f68316b05e374bc2b30b4d6dc1  YujiBoku.ttf
```
