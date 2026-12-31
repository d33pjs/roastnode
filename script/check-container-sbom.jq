# Normalize the two Syft output formats. Check every copy of Psych, including
# the Ruby distribution's default gems, as well as the native ELF packages.
(.components // .packages) | map({name, version: (.version // .versionInfo)}) |
any(.[]; .name == "wolfi-baselayout") and
any(.[]; .name == "libvips" and (.version | length) > 0) and
any(.[]; .name == "cgif" and (.version | length) > 0) and
any(.[]; .name == "psych") and
all(.[] | select(.name == "psych"); .version == $psych)
