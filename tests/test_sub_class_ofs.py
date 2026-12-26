#!/usr/bin/env python3

import sys
import xml.etree.ElementTree as ET

FDO_XMLNS = "{http://www.freedesktop.org/standards/shared-mime-info}"


def test_sub_class_ofs(fdo_xml: str) -> int:

    with open(fdo_xml, "rb") as f:
        tree = ET.parse(f)

    errors = 0

    parents = {}
    sub_class_ofs = set()
    for elem in tree.findall(f"{FDO_XMLNS}mime-type"):
        mime_type = elem.attrib["type"]
        parents.setdefault(mime_type, [])
        for elem in elem.findall(f"{FDO_XMLNS}sub-class-of"):
            sub_class_of = elem.attrib["type"]

            if mime_type == sub_class_of:
                print(f"{fdo_xml}: type {mime_type} is sub-class-of itself",
                      file=sys.stderr)
                errors += 1
            else:
                parents[mime_type].append(sub_class_of)

            sub_class_ofs.add(sub_class_of)

    assert parents and sub_class_ofs

    for not_found in sorted(sub_class_ofs - parents.keys()):
        print(f"{fdo_xml}: parent sub-class-of type {not_found} not found",
              file=sys.stderr)
        errors += 1

    checked = set()
    path = []

    def visit(child: str) -> None:
        nonlocal errors
        if child in checked:
            return
        if child in path:
            cycle = path[path.index(child):] + [child]
            print(f"{fdo_xml}: sub-class-of cycle: {' -> '.join(cycle)}",
                  file=sys.stderr)
            errors += 1
            return

        path.append(child)
        for parent in parents.get(child, []):
            visit(parent)
        path.pop()
        checked.add(child)

    for mime_type in parents:
        visit(mime_type)

    return errors


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(f"Usage: {__file__} FREEDESKTOP_ORG_XML", file=sys.stderr)
        sys.exit(2)

    sys.exit(test_sub_class_ofs(sys.argv[1]) and 1 or 0)
