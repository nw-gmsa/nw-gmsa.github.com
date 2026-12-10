"""Make the IG Publisher's generated OpenAPI files usable in Swagger UI.

The publisher points each response and request schema at the whole FHIR R4 JSON Schema
(https://hl7.org/fhir/R4/fhir.schema.json#/definitions/<Type>, 3.4 MB, 680 mutually recursive
definitions) and the XML content types at the FHIR .xsd files. Swagger UI tries to resolve the JSON
Schema when an operation is expanded and locks up; the .xsd references are not valid OpenAPI schemas.

This script rewrites each <output>/*.openapi.json in place:
- a $ref to fhir.schema.json becomes a small object schema naming the resource, linking to its page
  in the FHIR R4 specification;
- content entries whose schema is an .xsd reference (the XML media types) are removed.

Usage: python3 .github/scripts/lighten_openapi.py output
Standard library only.
"""

import glob
import json
import os
import re
import sys

FHIR_SCHEMA = re.compile(r"^https?://hl7\.org/fhir/R4/fhir\.schema\.json#/definitions/(\w+)$")


def light_schema(resource_type):
    return {
        "type": "object",
        "description": f"A FHIR R4 {resource_type} resource "
                       f"(https://hl7.org/fhir/R4/{resource_type.lower()}.html)",
        "properties": {"resourceType": {"type": "string", "enum": [resource_type]}},
        "externalDocs": {"url": f"https://hl7.org/fhir/R4/{resource_type.lower()}.html"},
    }


def lighten(node):
    """Return (node, changes) with the heavy schema references replaced."""
    changes = 0
    if isinstance(node, dict):
        ref = node.get("$ref")
        if isinstance(ref, str):
            m = FHIR_SCHEMA.match(ref)
            if m:
                return light_schema(m.group(1)), 1
        if "content" in node and isinstance(node["content"], dict):
            for media, body in list(node["content"].items()):
                schema = body.get("schema", {}) if isinstance(body, dict) else {}
                if str(schema.get("$ref", "")).endswith(".xsd"):
                    del node["content"][media]
                    changes += 1
        for key, value in list(node.items()):
            node[key], n = lighten(value)
            changes += n
    elif isinstance(node, list):
        for i, value in enumerate(node):
            node[i], n = lighten(value)
            changes += n
    return node, changes


def main(output_dir):
    files = sorted(glob.glob(os.path.join(output_dir, "*.openapi.json")))
    for path in files:
        with open(path, encoding="utf-8-sig") as f:
            spec = json.load(f)
        spec, changes = lighten(spec)
        with open(path, "w", encoding="utf-8") as f:
            json.dump(spec, f, indent=2, ensure_ascii=False)
            f.write("\n")
        print(f"{os.path.basename(path)}: {changes} schema references lightened")
    if not files:
        print(f"no *.openapi.json files in {output_dir}")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "output")
