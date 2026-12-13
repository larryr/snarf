# snarf

This directory is a release of snarf, a port of Plan 9's Acme editor. It is
the program you run. It is not a source tree.

## macOS

The tarball contains `snarf` and `devdraw`. Keep them in the same directory.
The binaries are unsigned, so after unpacking run:

```
xattr -d com.apple.quarantine snarf devdraw
./snarf
```

## Linux

The tarball contains `snarf` only. It needs plan9port's `devdraw`. Set
`$PLAN9` to the plan9port tree, or set `$DEVDRAW` to the `devdraw` binary,
then run `./snarf`.

## How snarf finds devdraw

The first match wins:

1. `$DEVDRAW`, if it names a binary that can be executed
2. `devdraw` in the same directory as `snarf`
3. `$PLAN9/bin/devdraw`
4. `devdraw` on `$PATH`

Startup prints which one it chose.

## Running

```
snarf [-b] [-colors=NAME] [file ...]
```

Each file or directory gets a window. A name that does not exist yet opens
as an empty window, and Put creates it. Relative names are taken from the
current directory. With no names, snarf opens the current directory.

`snarf -b` types into the window you last clicked, instead of the one under the pointer. `snarf -h` prints a short help line. `snarf --version` prints the build.
`snarf -colors=NAME` picks a color scheme; an unknown name lists the
schemes and exits.

## License

The snarf program is MIT, copyright 2026 Larry Rau. The `LICENSE` file in
this directory is that text. The source is at https://github.com/larryr/snarf.

The name Snarf is not part of that license. Larry Rau retains it. An
unmodified copy of the snarf source, or a build of it, may be called Snarf.
A version with different code needs another name.

`devdraw` on macOS is built from plan9port and remains under the MIT license
of the Plan 9 Foundation, with portions copyright Russ Cox and Google Inc.
See `NOTICE`.
