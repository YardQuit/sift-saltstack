# Name: csvdt
# Website: https://github.com/Tuatara-Editor/tuatara-csvdt
# Description: Parse and normalise CSV on the command line, converting timestamps
#              between epoch, ISO 8601 and Windows FILETIME forms and localising
#              them to a time zone.
# Category:
# Author: Michael A Jones
# License: GPL-3.0-or-later
# Notes: csvdt
#
# Upstream publishes one statically linked musl binary for Linux on each of x86-64
# and aarch64; the file is picked by osarch. Pinned to the version's own tag rather
# than the rolling 'release' tag: that one is rebuilt monthly against a newer
# tzdata, so its checksum moves. The published names carry a target triple; the
# installed command is 'csvdt'.
{%- set version = "1.4.4" -%}
{%- set base_url = "https://github.com/Tuatara-Editor/tuatara-csvdt/releases/download" -%}
{%- if grains["osarch"] == "aarch64" or grains["osarch"] == "arm64" -%}
{%- set target = "aarch64-unknown-linux-musl" -%}
{%- set hash = "caff9ea5022b774a3b3e1384451dabbb34e2d8ccee7968d5911534b80f4e6bf2" -%}
{%- else -%}
{%- set target = "x86_64-unknown-linux-musl" -%}
{%- set hash = "83e3b7a59e4723210f68cf534ef28ee856744a6c232d461bf1878cc4e302111c" -%}
{%- endif %}

sift-scripts-csvdt:
  file.managed:
    - name: /usr/local/bin/csvdt
    - source: "{{ base_url }}/{{ version }}/csvdt-{{ target }}"
    - source_hash: sha256={{ hash }}
    - mode: 0755
    - makedirs: True
    - keep_source: True

sift-scripts-csvdt-mandir:
  file.directory:
    - name: /usr/local/share/man/man1
    - makedirs: True

# csvdt renders its own manual page from the same definitions that parse its
# options, so the page cannot drift from the binary that answers the commands.
# mandb is tolerated as absent -- man-db rescans the manpath without it.
sift-scripts-csvdt-man:
  cmd.run:
    - name: /usr/local/bin/csvdt --generate-man > /usr/local/share/man/man1/csvdt.1 && (mandb -q || true)
    - onchanges:
      - file: sift-scripts-csvdt
    - require:
      - file: sift-scripts-csvdt-mandir
