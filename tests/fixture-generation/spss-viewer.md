# SPSS Viewer fixtures

## Viewer samples

Both `test.spv` and `heading.spv` derive from the [savReaderWriter sample from issue 151](https://github.com/fomcl/savreaderwriter/blob/7209a7e22f9b0552d013908975b4bd886a8c405b/savReaderWriter/test_data/spssio_test.spv).
`test.spv` is the first 4096 bytes. `heading.spv` repacks the first
`_heading.xml` member under the name `outputViewer0000000000_heading.xml`.
Neither fixture is intended to be opened as a full Viewer document.

Both fixtures are covered by the [upstream MIT license](https://github.com/fomcl/savreaderwriter/blob/7209a7e22f9b0552d013908975b4bd886a8c405b/COPYRIGHT):

Copyright © 2013 Albert-Jan Roskam

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

## Controls

`spv-member-prefix.zip` has a first member with a longer name that starts with
the Viewer member name. `syncback-profile.sps` is a synthetic ZIP with a
settings member and the filename suffix used by [SyncBack profile exports](https://www.2brightsparks.com/syncback/help/exportingimportingprofiles.htm).
It contains no export data and is not meant to be imported by SyncBack.

To regenerate the four ZIP-based fixtures, place `spssio_test.spv` in a
scratch directory and run this script there:

```python
from pathlib import Path
from zipfile import ZipFile, ZipInfo

sample = Path("spssio_test.spv")
Path("test.spv").write_bytes(sample.read_bytes()[:4096])
with ZipFile(sample) as archive:
    heading = next(name for name in archive.namelist() if name.endswith("_heading.xml"))
    heading_xml = archive.read(heading)

for filename, member, payload in (
    ("heading.spv", "outputViewer0000000000_heading.xml", heading_xml),
    ("spv-member-prefix.zip", "outputViewer0000000000.xml.bak",
     b"This is not an SPSS Viewer structure member."),
    ("syncback-profile.sps", "Example_Settings.ini", b"[Profile]\nName=Example\n"),
):
    with ZipFile(filename, "w") as archive:
        archive.writestr(ZipInfo(member), payload)
```

Generate the independent SPIR-V control with
`glslangValidator -V empty.comp -o spirv-compute.spv` and check it with
`spirv-val --target-env vulkan1.0 spirv-compute.spv`. `empty.comp` contains:

```glsl
#version 450
layout(local_size_x=1) in;
void main() {}
```
