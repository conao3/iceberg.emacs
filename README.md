# iceberg.emacs

Iceberg is a dark blue color theme for Emacs. It is a port of
[cocopon's Iceberg color scheme for Vim](https://cocopon.github.io/iceberg.vim/).

## Screenshot

![Iceberg theme for Emacs](https://live.staticflickr.com/65535/51479421757_b0286c900a_b.jpg)

## Features

- Dark blue backgrounds and syntax highlighting in the Iceberg palette.
- Built-in completion faces for `*Completions*` and inline previews on Emacs
  versions that provide `completion-preview-mode`. The theme does not enable
  that mode.
- Normal and bright ANSI colors in buffers that already use `ansi-color`
  (Emacs 28 and later). The theme does not enable ANSI processing or change
  the terminal emulator's palette.
- Faces for built-in packages such as Dired, Diff, Ido, and Org, and for
  optional packages including Company, Ivy/Counsel, Flycheck, Markdown Mode,
  diff-hl, Neotree, Rainbow Delimiters, and Doom Modeline.

## Installation

### Manual installation

Place `iceberg-theme.el` in a local directory and add that directory to
`custom-theme-load-path` (not just `load-path`):

```elisp
(add-to-list 'custom-theme-load-path "~/path/to/iceberg.emacs/")
(load-theme 'iceberg t)
```

### Using use-package with a local checkout

```elisp
(use-package iceberg-theme
  :load-path "~/path/to/iceberg.emacs/"
  :config
  (load-theme 'iceberg t))
```

## Development

Run `make check` to test the theme and byte-compile it with warnings treated
as errors. The checks use only Emacs and its built-in packages; they do not
download optional packages. Use `make check EMACS=/path/to/emacs` to check
another installed Emacs.

## Credits

- Original colorscheme: [cocopon](https://github.com/cocopon)
- Emacs port: [apnsngr](https://github.com/apnsngr)
- Modifications: [minorugh](https://github.com/minorugh)

## License

The repository includes the [GPL-3.0 license text](LICENSE). The original
theme's MIT notice and author credits are retained in `iceberg-theme.el`.
