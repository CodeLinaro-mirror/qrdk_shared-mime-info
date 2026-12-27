# Source map detection fixtures

Source maps are [JSON documents](https://tc39.es/ecma426/#sec-source-map-format).
These fixtures check recognition by the compound filename suffix, not by
content alone:

- `source-map.js.map`, `source-map.mjs.map`, `source-map.cjs.map`: JavaScript
  source maps emitted from `.ts`, `.mts` and `.cts` inputs, respectively.
- `source-map.d.ts.map`, `source-map.d.mts.map`, `source-map.d.cts.map`:
  declaration maps emitted from the same three inputs.
- `source-map.css.map`: a source map emitted when minifying CSS.

From an empty directory with TypeScript 5.8.3 (`tsc`) and esbuild 0.25.12
(`esbuild`) on `PATH`, run:

```sh
printf 'export const tsValue = 1;\n' > source-map.ts
printf 'export const mtsValue = 2;\n' > source-map.mts
printf 'export const ctsValue = 3;\n' > source-map.cts
printf '.example { color: red; }\n' > source-map-input.css

tsc --module nodenext --sourceMap --declaration --declarationMap \
  --outDir output source-map.ts source-map.mts source-map.cts
esbuild source-map-input.css --minify --sourcemap --outfile=output/source-map.css
```

Only the seven `output/*.map` files are used, without modification.
