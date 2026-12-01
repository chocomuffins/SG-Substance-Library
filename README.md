# SG Substance Library

A free set of **Substance Designer** nodes by Stefan "Chocomuffin" Groenewoud: image math nodes (grayscale and colour), texture tools and normal map tools.

39 nodes in three packages. Every node is prefixed `SG_` so it is easy to find with the Library search.

## Install

1. Download the zip and unzip it.
2. Put the three `.sbs` files in a folder you keep for libraries.
3. Either open them in Designer (**File → Open**, they appear in the Explorer), or add that folder to your library paths in **Edit → Preferences** so the nodes show up in the Library panel. The exact preference name varies a little by Designer version.
4. Search for `SG_` in the Library, or drag a graph from the Explorer into your graph.

SG-Texture-Tools (Fractal) and SG-Normal-Nodes contain While-loop graphs, so the library needs Designer 13.0 or newer.

## What is inside

### SG-Image-Nodes.sbs (25 nodes, image nodes)
Per-pixel math as Pixel Processors. Each grayscale node has a `(Color)` version that runs the grayscale node on R, G and B and passes alpha through. Changing a grayscale node changes its colour version too.

| Node | What it does | Parameters |
|---|---|---|
| Abs | Absolute value | |
| Frac | Fractional part, a repeating 0-1 sawtooth | |
| Floor | Rounds down to a whole number | |
| Square | x * x | |
| Sign | -1, 0 or 1 | |
| Modulo | Repeats between 0 and B | B |
| Smoothstep | Smooth 0-1 transition between two edges | Edge 0, Edge 1 |
| Inverse Lerp | Where the pixel sits between A and B (not clamped) | A, B |
| Step | 1 where the pixel is at or above Edge, else 0 | Edge |
| Average Luminance | One flat grayscale value, the average luminance (Rec.709) | Mask, Use Alpha |
| Average Color | One flat colour, the average of the input | Mask, Use Alpha |
| Rescale Albedo | Scales an albedo so its average linear luminance hits a target | Mask, Target, Strength, Use Alpha |
| Blend Luminance Preserved | Blends two colour images, then restores the background luminance (Rescale or Shift) | Mask, Opacity, Shift Mode, Use Alpha |
| Albedo Range Check | Marks albedo pixels outside a luminance range: blue too dark, red too bright (defaults 30 and 240 in 8-bit sRGB) | Min, Max, Opacity |
| Localized Contrast | Contrast pivoting on the average luminance instead of 0.5, colour kept | Mask, Contrast |
| Normalize Color | Auto levels: stretches the darkest value to 0 and the brightest to 1 (from the luminance min and max), colour kept | Strength |

Notes:
- Floor, Frac, Sign, Abs and the derivative nodes are meant for 32-bit float images. Set the Output Format accordingly if your input is 8-bit.
- The Average nodes weight pixels by the Mask and, if Use Alpha is on, by the alpha channel. An unconnected Mask counts every pixel.
- Rescale Albedo treats the input as sRGB, works in linear, and converts back. Blend Luminance Preserved and Average Color use the values as stored.

### SG-Texture-Tools.sbs (10 nodes, image nodes)
| Node | What it does |
|---|---|
| Gloss to Roughness | roughness = 1 - sqrt(gloss) |
| Roughness to Gloss | gloss = (1 - roughness)^2 |
| Fractal | Layers the input over itself at doubling tiling (1x, 2x, 4x, ...), up to 12 iterations. Parameters: Iterations, Opacity, Falloff, Blend Mode |
| Fractal Color | Colour version of Fractal |
| DDX / DDY | Horizontal and vertical derivative of the luminance (signed, 32-bit float) |
| FWidth | abs(ddx) + abs(ddy), like HLSL `fwidth` |
| DDX (Color) / DDY (Color) / FWidth (Color) | Colour versions of the three above |

Fractal uses a While loop with one texture sample per iteration, so cost grows with Iterations (1 to 12). It needs a Designer version that has the While loop (13.0 or newer); older versions cannot open the loop graph.

### SG-Normal-Nodes.sbs (4 nodes, normal maps)
| Node | What it does | Parameters |
|---|---|---|
| Normal Variance | Variance per pixel, over a disk of normals around each pixel (While loop) | Radius, Samples |
| Normal To Roughness | Adds the roughness caused by normal map detail to a base roughness: (roughness^4 + Strength x variance)^(1/4) | Radius, Samples, Roughness, Use Roughness Input, Strength |
| Normal To Rotation Map | Turns the XY direction of the normals into a 0-1 rotation map (0 = +X, 0.25 = +Y, 0.5 = -X, 0.75 = -Y), for driving rotation inputs such as Tile Sampler or Directional Warp. Flat normals give 0 | |
| Normal Derive Z | Rebuilds the Z (blue) channel from X and Y: z = sqrt(1 - x^2 - y^2). Work in progress | |

Input is a tangent-space normal map (0-1 encoded). Normals are decoded and normalized before averaging. Normal Variance and Normal To Roughness use a While loop (Samples 1 to 32).

## License

MIT. Free for personal and commercial use, including in shipped projects. See [LICENSE](LICENSE).

## Author

Stefan "Chocomuffin" Groenewoud
