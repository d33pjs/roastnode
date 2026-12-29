.bomFormat == "CycloneDX" and (.specVersion == "1.6" or .specVersion == "1.7") and
.metadata.component.name == "roastnode" and .metadata.component.version == $version and
any(.metadata.tools.components[]; (.name | ascii_downcase) == $generator) and
any(.components[]; .name == "rails" and (.purl // "" | startswith("pkg:gem/rails@")))
