# SPIR-V detection fixtures

Generate these files in an empty directory with [SPIRV-Tools](https://github.com/KhronosGroup/SPIRV-Tools) and Python 3. The binary fixtures are the same minimal compute shader in the two byte orders described in the [SPIR-V specification](https://registry.khronos.org/SPIR-V/specs/unified1/SPIRV.html#Magic). Its only literal string is empty, so swapping its 32-bit words does not introduce a string byte-order dependency in this fixture.

The ZIP and the disassembled shader deliberately use `.spv`: a filename alone must not identify a SPIR-V binary module.

```sh
cat >compute.spvasm <<'EOF'
OpCapability Shader
OpMemoryModel Logical GLSL450
OpEntryPoint GLCompute %main ""
OpExecutionMode %main LocalSize 1 1 1
%void = OpTypeVoid
%fn = OpTypeFunction %void
%main = OpFunction %void None %fn
%entry = OpLabel
OpReturn
OpFunctionEnd
EOF
spirv-as --target-env spv1.0 compute.spvasm -o compute.spv

python3 - <<'PY'
from pathlib import Path
from struct import iter_unpack, pack
from zipfile import ZipFile, ZipInfo

module = Path('compute.spv').read_bytes()
order = {b'\x03\x02\x23\x07': '<', b'\x07\x23\x02\x03': '>'}[module[:4]]
words = tuple(word for (word,) in iter_unpack(f'{order}I', module))
Path('spirv-compute-le.spv').write_bytes(pack(f'<{len(words)}I', *words))
Path('spirv-compute-be.spv').write_bytes(pack(f'>{len(words)}I', *words))

with ZipFile('spirv-not-shader-zip.spv', 'w') as archive:
    archive.writestr(ZipInfo('notes.txt'), b'Field observations.\n')
PY

spirv-val --target-env vulkan1.0 spirv-compute-le.spv
spirv-val --target-env vulkan1.0 spirv-compute-be.spv
spirv-dis --no-header --no-indent --raw-id spirv-compute-le.spv -o spirv-assembly.spv
spirv-dis --no-header --no-indent --raw-id spirv-compute-be.spv -o compute-be.spvasm
cmp spirv-assembly.spv compute-be.spvasm
```
