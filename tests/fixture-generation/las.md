# LAS and LASzip detection fixtures

Run the following from `tests/mime-detection/`. PDAL 2.10.2 with LAZ support
was used to write the same synthetic point as LAS 1.2 and LASzip-compressed
LAS 1.2. Both files use point data record format 3 (byte 104 is `0x03` for
LAS and `0x83` for LAZ).

```sh
printf 'X,Y,Z\n1,2,3\n' > point.csv
pdal translate point.csv las-point.las \
    --writers.las.minor_version=2 --writers.las.dataformat_id=3 \
    --writers.las.creation_doy=1 --writers.las.creation_year=2025
pdal translate point.csv laszip-point.laz \
    --writers.las.minor_version=2 --writers.las.dataformat_id=3 \
    --writers.las.creation_doy=1 --writers.las.creation_year=2025
pdal translate point.csv las-legacy-source.las \
    --writers.las.minor_version=2 --writers.las.dataformat_id=0 \
    --writers.las.creation_doy=1 --writers.las.creation_year=2025
printf '2,3,4\n' >> point.csv
pdal translate point.csv laszip-copc-no-extension --writer=writers.copc \
    --writers.copc.creation_doy=1 --writers.copc.creation_year=2025 \
    --writers.copc.fixed_seed=true --writers.copc.threads=1
rm point.csv
python3 - <<'PY'
from pathlib import Path

las = Path("las-point.las").read_bytes()
laz = Path("laszip-point.laz").read_bytes()
assert las[:4] == laz[:4] == b"LASF"
assert las[104] == 0x03 and laz[104] == 0x83

legacy_source = Path("las-legacy-source.las")
legacy = bytearray(legacy_source.read_bytes()[:105])
assert legacy[24:26] == b"\x01\x02" and legacy[104] == 0
legacy[25] = 0
Path("las-legacy-header.las").write_bytes(legacy)
legacy_source.unlink()

Path("laszip-no-extension").write_bytes(laz)
Path("las-truncated.las").write_bytes(las[:104])
Path("las-invalid-signature.las").write_bytes(b"\0" * 4 + las[4:])
Path("las-reserved-bit.las").write_bytes(las[:104] + b"\x43" + las[105:])
Path("laszip-reserved-bit").write_bytes(laz[:104] + b"\xc3" + laz[105:])
Path("las-well-log.las").write_text(
    "~Version Information\n"
    "VERS. 2.0 : CWLS LOG ASCII STANDARD\n"
    "WRAP. NO : ONE LINE PER DEPTH STEP\n"
    "~Well Information\n"
    "STRT.M 100.0 : START DEPTH\n"
    "STOP.M 101.0 : STOP DEPTH\n"
    "STEP.M 1.0 : STEP\n"
    "NULL. -999.25 : NULL VALUE\n"
    "~Curve Information\n"
    "DEPT.M : DEPTH\n"
    "GR.API : GAMMA RAY\n"
    "~ASCII\n"
    "100.0 42.0\n"
    "101.0 43.0\n",
    encoding="ascii",
    newline="\n",
)
PY
```

The text sample represents the unrelated Log ASCII Standard, which also uses
`.las`. The truncated and modified binary fixtures test signature boundaries;
they are not valid point clouds.

`las-legacy-header.las` is a synthetic LAS 1.0 header prefix using point
record format `0x00`. It tests MIME recognition, not point decoding.
`laszip-copc-no-extension` covers the COPC profile of LASzip-compressed LAS 1.4.
It uses record format 6 and exercises content detection without the LAZ glob.

References:

- https://www.iana.org/assignments/media-types/application/vnd.las
- https://www.iana.org/assignments/media-types/application/vnd.laszip
- https://copc.io/#implementation
- https://github.com/PDAL/PDAL/blob/2.10.2/io/private/las/Header.hpp
- https://github.com/LASzip/LASzip/blob/master/src/laszip_dll.cpp
