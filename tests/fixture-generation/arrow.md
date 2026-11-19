# Apache Arrow detection fixtures

Synthetic two-row IPC datasets generated with pyarrow 26.0.0. File magic includes both padding bytes from the IANA registration. Stream continuation markers alone are not unique. The malformed prefix is a negative regression test.

References:
https://www.iana.org/assignments/media-types/application/vnd.apache.arrow.file
https://www.iana.org/assignments/media-types/application/vnd.apache.arrow.stream
https://arrow.apache.org/docs/format/Columnar.html
