# prethumb

Pre-generate thumbnails for files following the freedesktop thumbnail specification.

Useful on KDE Plasma (Dolphin) and other Linux desktops when you have large collections of images, videos or **3D/CAD models**. It avoids regenerating thumbnails every time you browse a folder.

Thumbnails are stored in `~/.cache/thumbnails/` with proper `Thumb::URI` / `Thumb::MTime` metadata so file managers can reuse them without re-reading the original (often large) files.

## Features

- Supports lots of formats via system tools:
  - **Images**: glycin + ImageMagick (jpeg, png, webp, avif, heif, jxl, svg, tiff, gif, bmp...)
  - **Videos**: ffmpegthumbnailer (mp4, mkv, mov, avi, webm, m4v...)
  - **3D / CAD** via [F3D](https://f3d.app/): glb, gltf, stl, 3mf, obj, ply, fbx, dae, step, stp, iges, 3ds, off, abc, usd/usdz, vdb, wrl, vrml, pts, vtk*, brep, xbf, dxf, etc.
  - Blender files (.blend) via blender-thumbnailer

- Respects freedesktop thumbnail spec
- Skips files already in cache
- Case-insensitive matching
- Works on external drives, big folders, etc.

## Usage

```bash
# Basic
./prethumb /path/to/folder

# With size (normal=128px default, large=256, x-large=512)
./prethumb /path/to/3d/models large

# On an external drive
./prethumb /run/media/user/MyDrive normal
```

You can run it periodically or after copying lots of new files.

## Installation

```bash
git clone https://github.com/ledutheo/prethumb.git
cd prethumb

# Recommended (user install)
./install.sh

# Or system-wide
sudo PREFIX=/usr/local ./install.sh

# Or custom location
PREFIX=$HOME/bin ./install.sh
```

The `install.sh` script supports:

- Install (default)
- Backup of existing installation before overwriting
- Uninstall (`--uninstall` or `-u`)
- More safety checks (permissions, existing version, tool availability)
- Custom `PREFIX`

There is also a separate small `uninstall.sh` for convenience:

```bash
./uninstall.sh
PREFIX=$HOME/bin ./uninstall.sh
```

Examples:
```bash
./install.sh                    # ~/.local/bin
PREFIX=$HOME/bin ./install.sh
./install.sh --uninstall
./uninstall.sh
sudo PREFIX=/usr/local ./install.sh
```

After installation you can just run `prethumb` from anywhere.

Requires (most are usually present on Manjaro/KDE):

- f3d (for 3D)
- glycin-thumbnailer (images)
- ImageMagick (magick/convert)
- ffmpegthumbnailer (videos)
- blender-thumbnailer (for .blend)

On Arch/Manjaro:

```bash
sudo pacman -S f3d glycin imagemagick ffmpegthumbnailer blender
# blender-thumbnailer may come with blender or separate
```

## Why?

File managers like Dolphin generate thumbnails on the fly. For big meshes, point clouds, or high-res videos this can be slow, use CPU/GPU, and re-do work every time.

`prethumb` does it once (or when files change via mtime check in the cache) and reuses the results.

## License

MIT (or whatever you want)

## Credits

Uses the excellent thumbnailers already present on modern Linux desktops (F3D, glycin, etc.).
