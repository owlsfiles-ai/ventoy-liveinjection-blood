# ventoy-live-injection (Blood edition)

Pack files for the Ventoy **live injection** plugin, which copies
your files into a Linux live OS at boot (see the
[Ventoy live injection docs](https://www.ventoy.net/en/doc_live_injection.html)).

This re-implements upstream `pack.sh`/`pack.bat` with a self-contained,
deterministic ustar + gzip writer — no `tar`, `dos2unix` or bundled
`7za*.exe` needed — producing exactly the layout Ventoy expects:
`live_injection_<uuid>/hook.sh`, `distro/**.sh` and `sysroot.tar.gz`.

This is the **Blood edition**; a functionally identical
rust edition lives in
[ventoy-liveinjection-rust](https://github.com/owlsfiles-ai/ventoy-liveinjection-rust).
Upstream project: https://github.com/ventoy/LiveInjection

## Usage

```sh
mkdir -p sysroot/home/ubuntu/Desktop
echo hello > sysroot/home/ubuntu/Desktop/test.txt
ventoy-live-injection pack sysroot -o live_injection.tar.gz
ventoy-live-injection verify live_injection.tar.gz
ventoy-live-injection list live_injection.tar.gz
ventoy-live-injection hooks --out my-hooks   # customise, then:
ventoy-live-injection pack sysroot --hooks-dir my-hooks
```
Then reference the archive from `/ventoy/ventoy.json` under
`"injection"`. `SYSROOT_DIR` mirrors the live root: files under
`sysroot/home/ubuntu/Desktop/` land in `/home/ubuntu/Desktop/`.

## Notes and honest limits

- **Two upstream hook bugs are fixed** in the embedded scripts
  (reported upstream: https://github.com/ventoy/LiveInjection/issues/4): (1) `injection_common/dracut/fallback` hooks
  called `chown_for_live` without ever sourcing
  `distro/functions.sh`, so the live-user ownership fix silently
  never ran on arch/manjaro/dracut/fallback; (2)
  `distro/fallback/hook.sh` copied `injection_common_hook.sh` into
  `/hooks/` but edited `/init` to run `injection_fallback_hook.sh`,
  which was never copied, so the fallback path injected nothing.
  Sourcing paths are also made absolute.
- The gzip writer uses stored (uncompressed) deflate blocks: valid
  gzip that busybox `tar -xzf` reads, larger than a compressed
  archive. `list`/`verify` therefore only read archives written by
  this tool; use `tar -tzf` for others.
- Symlinks inside the sysroot are rejected rather than followed.

## Build

```sh
blood test .
blood check .
blood build . -o ventoy-live-injection
./ventoy-live-injection --help
```
Requires the Blood toolchain (`blood` on PATH). No external packages.

## Licence

GPL-3.0-or-later. Adapted from the upstream Ventoy project named
above (GPL-3.0 where upstream states one); not affiliated with or
endorsed by the Ventoy project. Windows-derived template binaries,
where relevant, are not included and remain their owners' property.
